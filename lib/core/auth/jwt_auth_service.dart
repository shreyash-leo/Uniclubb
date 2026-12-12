import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class JwtAuthException implements Exception {
  const JwtAuthException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class JwtUser {
  const JwtUser({
    required this.id,
    this.email,
    this.fullName,
    this.claims = const <String, dynamic>{},
  });

  final String id;
  final String? email;
  final String? fullName;
  final Map<String, dynamic> claims;
}

class JwtSession {
  const JwtSession({
    required this.accessToken,
    required this.claims,
    required this.user,
    this.refreshToken,
    this.expiresAt,
    this.issuedAt,
  });

  final String accessToken;
  final String? refreshToken;
  final Map<String, dynamic> claims;
  final JwtUser user;
  final DateTime? expiresAt;
  final DateTime? issuedAt;

  bool get isExpired =>
      expiresAt != null && DateTime.now().toUtc().isAfter(expiresAt!);

  bool get isExpiringSoon =>
      expiresAt != null &&
      DateTime.now()
          .toUtc()
          .isAfter(expiresAt!.subtract(const Duration(seconds: 30)));

  static JwtSession parse(
    String rawToken, {
    String? refreshToken,
    bool allowExpired = false,
  }) {
    final normalizedToken = _stripBearerPrefix(rawToken);
    if (normalizedToken.isEmpty) {
      throw const JwtAuthException('Enter a JWT access token.');
    }

    final segments = normalizedToken.split('.');
    if (segments.length != 3 || segments.any((segment) => segment.isEmpty)) {
      throw const JwtAuthException(
        'Invalid JWT format. Expected header.payload.signature.',
      );
    }

    final Map<String, dynamic> claims;
    try {
      final padded = base64Url.normalize(segments[1]);
      final decoded = utf8.decode(base64Url.decode(padded));
      final jsonValue = jsonDecode(decoded);
      if (jsonValue is! Map<String, dynamic>) {
        throw const JwtAuthException('JWT payload must be a JSON object.');
      }
      claims = Map<String, dynamic>.unmodifiable(jsonValue);
    } on JwtAuthException {
      rethrow;
    } catch (_) {
      throw const JwtAuthException('Could not decode JWT payload.');
    }

    final sub = claims['sub'];
    if (sub is! String || sub.trim().isEmpty) {
      throw const JwtAuthException(
        'JWT is missing a valid "sub" (user ID) claim.',
      );
    }

    final exp = _epochSecondsToDateTime(claims['exp']);
    final iat = _epochSecondsToDateTime(claims['iat']);

    final metadata = claims['user_metadata'];
    final fullName = _firstNonEmptyString([
      claims['name'],
      claims['full_name'],
      if (metadata is Map) metadata['full_name'],
      if (metadata is Map) metadata['name'],
    ]);

    final email = _firstNonEmptyString([claims['email']]);

    final session = JwtSession(
      accessToken: normalizedToken,
      refreshToken: _normalizeOptional(refreshToken),
      claims: claims,
      user: JwtUser(
        id: sub.trim(),
        email: email,
        fullName: fullName,
        claims: claims,
      ),
      expiresAt: exp,
      issuedAt: iat,
    );

    if (!allowExpired && session.isExpired) {
      throw const JwtAuthException('This JWT token has already expired.');
    }

    return session;
  }

  static String _stripBearerPrefix(String token) {
    final trimmed = token.trim();
    if (trimmed.length >= 7 &&
        trimmed.substring(0, 7).toLowerCase() == 'bearer ') {
      return trimmed.substring(7).trim();
    }
    return trimmed;
  }

  static String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  static DateTime? _epochSecondsToDateTime(Object? raw) {
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw * 1000, isUtc: true);
    }
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        (raw * 1000).round(),
        isUtc: true,
      );
    }
    return null;
  }

  static String? _firstNonEmptyString(List<Object?> candidates) {
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }
}

class JwtSignUpResult {
  const JwtSignUpResult({this.session, this.message});

  final JwtSession? session;
  final String? message;
}

class JwtAuthService {
  JwtAuthService({
    http.Client? httpClient,
    Future<SharedPreferences> Function()? prefsProvider,
    String? authBaseUrl,
  })  : _httpClient = httpClient ?? http.Client(),
        _prefsProvider = prefsProvider ?? SharedPreferences.getInstance,
        _authBaseUrl = (authBaseUrl ?? AppConfig.authBaseUrl).trim();

  static final JwtAuthService instance = JwtAuthService();

  static const _accessTokenKey = 'uniclub.jwt.access_token';
  static const _refreshTokenKey = 'uniclub.jwt.refresh_token';

  final http.Client _httpClient;
  final Future<SharedPreferences> Function() _prefsProvider;
  final String _authBaseUrl;

  final ValueNotifier<JwtSession?> sessionNotifier =
      ValueNotifier<JwtSession?>(null);
  final StreamController<JwtSession?> _sessionController =
      StreamController<JwtSession?>.broadcast();

  Future<JwtSession?>? _inFlightRefresh;

  bool get isApiConfigured =>
      _authBaseUrl.startsWith('https://') ||
      _authBaseUrl.startsWith('http://');

  JwtSession? get currentSession => sessionNotifier.value;
  JwtUser? get currentUser => sessionNotifier.value?.user;
  Stream<JwtSession?> get onSessionChange => _sessionController.stream;

  Future<void> initialize() async {
    final prefs = await _prefsProvider();
    final storedAccess = prefs.getString(_accessTokenKey);
    final storedRefresh = prefs.getString(_refreshTokenKey);
    if (storedAccess == null || storedAccess.trim().isEmpty) {
      _setSession(null);
      return;
    }

    try {
      final session = JwtSession.parse(
        storedAccess,
        refreshToken: storedRefresh,
        allowExpired: true,
      );
      if (session.isExpired) {
        if (session.refreshToken != null && isApiConfigured) {
          _setSession(session);
          final refreshed = await refreshSession();
          if (refreshed != null && !refreshed.isExpired) return;
        }
        await _clearPersistedTokens(prefs);
        _setSession(null);
        return;
      }
      _setSession(session);
    } on JwtAuthException {
      await _clearPersistedTokens(prefs);
      _setSession(null);
    }
  }

  Future<String?> validAccessToken() async {
    final session = currentSession;
    if (session == null) return null;

    if (session.isExpiringSoon) {
      if (session.refreshToken != null && isApiConfigured) {
        final refreshed = await refreshSession();
        if (refreshed != null && !refreshed.isExpired) {
          return refreshed.accessToken;
        }
      }
      if (session.isExpired) {
        await signOut();
        return null;
      }
    }
    return session.accessToken;
  }

  Future<JwtSession> signInWithToken({
    required String token,
    String? refreshToken,
  }) async {
    final session = JwtSession.parse(
      token,
      refreshToken: refreshToken,
    );
    await _persistSession(session);
    _setSession(session);
    return session;
  }

  Future<JwtSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final uri = _endpointUri('/auth/login');
    final body = await _postJson(
      uri,
      {'email': email.trim().toLowerCase(), 'password': password},
    );
    final tokens = _extractTokens(body);
    if (tokens.accessToken == null) {
      throw const JwtAuthException(
        'Auth server response did not include an access token.',
      );
    }
    return signInWithToken(
      token: tokens.accessToken!,
      refreshToken: tokens.refreshToken,
    );
  }

  Future<JwtSignUpResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final uri = _endpointUri('/auth/register');
    final body = await _postJson(
      uri,
      {
        'full_name': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
    final tokens = _extractTokens(body);
    if (tokens.accessToken != null) {
      final session = await signInWithToken(
        token: tokens.accessToken!,
        refreshToken: tokens.refreshToken,
      );
      return JwtSignUpResult(session: session);
    }
    final message = body['message'] as String?;
    return JwtSignUpResult(
      message: message?.trim().isNotEmpty == true
          ? message!.trim()
          : 'Account created. Sign in with your credentials.',
    );
  }

  Future<JwtSession?> refreshSession() {
    final existing = _inFlightRefresh;
    if (existing != null) return existing;

    final future = _performRefresh().whenComplete(() {
      _inFlightRefresh = null;
    });
    _inFlightRefresh = future;
    return future;
  }

  Future<JwtSession?> _performRefresh() async {
    final refreshToken = currentSession?.refreshToken;
    if (refreshToken == null || !isApiConfigured) {
      return null;
    }

    try {
      final uri = _endpointUri('/auth/refresh');
      final body = await _postJson(uri, {'refresh_token': refreshToken});
      final tokens = _extractTokens(body);
      if (tokens.accessToken == null) {
        await signOut();
        return null;
      }
      return await signInWithToken(
        token: tokens.accessToken!,
        refreshToken: tokens.refreshToken ?? refreshToken,
      );
    } on JwtAuthException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await signOut();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await validAccessToken();
    if (token == null) {
      throw const JwtAuthException('Sign in again before changing password.');
    }
    final uri = _endpointUri('/auth/change-password');
    await _postJson(
      uri,
      {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      bearerToken: token,
    );
  }

  Future<void> signOut() async {
    final prefs = await _prefsProvider();
    await _clearPersistedTokens(prefs);
    _setSession(null);
  }

  Uri _endpointUri(String path) {
    if (!isApiConfigured) {
      throw const JwtAuthException(
        'AUTH_BASE_URL is not configured. Use "Sign in with JWT token" or pass --dart-define=AUTH_BASE_URL=...',
      );
    }
    final normalizedBase = _authBaseUrl.endsWith('/')
        ? _authBaseUrl.substring(0, _authBaseUrl.length - 1)
        : _authBaseUrl;
    return Uri.parse('$normalizedBase$path');
  }

  Future<Map<String, dynamic>> _postJson(
    Uri uri,
    Map<String, dynamic> payload, {
    String? bearerToken,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
    };

    final http.Response response;
    try {
      response = await _httpClient.post(
        uri,
        headers: headers,
        body: jsonEncode(payload),
      );
    } catch (_) {
      throw const JwtAuthException(
        'Could not reach the authentication server. Check your connection.',
      );
    }

    final decoded = _decodeJsonBody(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = decoded['error'] ??
          decoded['message'] ??
          decoded['detail'] ??
          'Authentication request failed (${response.statusCode}).';
      throw JwtAuthException(
        '$serverMessage',
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  Map<String, dynamic> _decodeJsonBody(String rawBody) {
    if (rawBody.trim().isEmpty) return const <String, dynamic>{};
    try {
      final value = jsonDecode(rawBody);
      if (value is Map<String, dynamic>) return value;
    } catch (_) {
      // Fall back to empty map so caller surfaces HTTP status error.
    }
    return const <String, dynamic>{};
  }

  ({String? accessToken, String? refreshToken}) _extractTokens(
    Map<String, dynamic> body,
  ) {
    final sources = <Map<String, dynamic>>[
      body,
      if (body['session'] is Map<String, dynamic>)
        body['session'] as Map<String, dynamic>,
      if (body['data'] is Map<String, dynamic>)
        body['data'] as Map<String, dynamic>,
    ];

    String? accessToken;
    String? refreshToken;
    for (final source in sources) {
      accessToken ??= _readToken(source, const [
        'access_token',
        'accessToken',
        'jwt',
        'token',
      ]);
      refreshToken ??= _readToken(source, const [
        'refresh_token',
        'refreshToken',
      ]);
    }
    return (accessToken: accessToken, refreshToken: refreshToken);
  }

  String? _readToken(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      final value = source[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  Future<void> _persistSession(JwtSession session) async {
    final prefs = await _prefsProvider();
    await prefs.setString(_accessTokenKey, session.accessToken);
    if (session.refreshToken != null) {
      await prefs.setString(_refreshTokenKey, session.refreshToken!);
    } else {
      await prefs.remove(_refreshTokenKey);
    }
  }

  Future<void> _clearPersistedTokens(SharedPreferences prefs) async {
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  void _setSession(JwtSession? session) {
    sessionNotifier.value = session;
    if (!_sessionController.isClosed) {
      _sessionController.add(session);
    }
  }
}
