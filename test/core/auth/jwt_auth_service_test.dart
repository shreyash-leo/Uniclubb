import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniclub/core/auth/jwt_auth_service.dart';

String _buildJwt(Map<String, dynamic> payload) {
  String encodeSegment(Map<String, dynamic> data) => base64Url
      .encode(utf8.encode(jsonEncode(data)))
      .replaceAll('=', '');

  final header = encodeSegment({'alg': 'HS256', 'typ': 'JWT'});
  final body = encodeSegment(payload);
  return '$header.$body.test-signature';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('JwtSession.parse', () {
    test('parses valid JWT claims and strips Bearer prefix', () {
      final exp =
          DateTime.now().toUtc().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
              1000;
      final token = _buildJwt({
        'sub': 'user-123',
        'email': 'student@uniclub.edu',
        'name': 'Ada Lovelace',
        'exp': exp,
      });

      final session = JwtSession.parse('Bearer $token');

      expect(session.accessToken, token);
      expect(session.user.id, 'user-123');
      expect(session.user.email, 'student@uniclub.edu');
      expect(session.user.fullName, 'Ada Lovelace');
      expect(session.isExpired, isFalse);
    });

    test('rejects malformed or missing sub tokens', () {
      expect(
        () => JwtSession.parse('not-a-jwt'),
        throwsA(isA<JwtAuthException>()),
      );

      final missingSub = _buildJwt({'email': 'a@b.com'});
      expect(
        () => JwtSession.parse(missingSub),
        throwsA(
          isA<JwtAuthException>().having(
            (e) => e.message,
            'message',
            contains('"sub"'),
          ),
        ),
      );
    });

    test('rejects expired token unless allowExpired is true', () {
      final expired = _buildJwt({
        'sub': 'user-123',
        'exp': 1000,
      });

      expect(
        () => JwtSession.parse(expired),
        throwsA(
          isA<JwtAuthException>().having(
            (e) => e.message,
            'message',
            contains('expired'),
          ),
        ),
      );

      final parsed = JwtSession.parse(expired, allowExpired: true);
      expect(parsed.isExpired, isTrue);
    });
  });

  group('JwtAuthService', () {
    test('signInWithToken persists session and restores on initialize',
        () async {
      final exp =
          DateTime.now().toUtc().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
              1000;
      final token = _buildJwt({
        'sub': 'user-abc',
        'email': 'member@campus.edu',
        'exp': exp,
      });

      final service = JwtAuthService();
      await service.signInWithToken(token: token, refreshToken: 'refresh-1');
      expect(service.currentUser?.id, 'user-abc');

      final restored = JwtAuthService();
      await restored.initialize();
      expect(restored.currentSession?.accessToken, token);
      expect(restored.currentSession?.refreshToken, 'refresh-1');
      expect(restored.currentUser?.email, 'member@campus.edu');

      await restored.signOut();
      expect(restored.currentSession, isNull);
    });

    test('signInWithPassword and refreshSession work with AUTH_BASE_URL',
        () async {
      final exp =
          DateTime.now().toUtc().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
              1000;
      final initialToken = _buildJwt({'sub': 'user-1', 'exp': exp});
      final refreshedToken = _buildJwt({'sub': 'user-1', 'exp': exp + 3600});

      final client = MockClient((request) async {
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'access_token': initialToken,
              'refresh_token': 'ref-1',
            }),
            200,
          );
        }
        if (request.url.path == '/auth/refresh') {
          return http.Response(
            jsonEncode({
              'access_token': refreshedToken,
              'refresh_token': 'ref-2',
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'error': 'Not found'}), 404);
      });

      final service = JwtAuthService(
        httpClient: client,
        authBaseUrl: 'https://auth.example.com',
      );

      final session = await service.signInWithPassword(
        email: 'user@example.com',
        password: 'Password123',
      );
      expect(session.user.id, 'user-1');

      final refreshed = await service.refreshSession();
      expect(refreshed?.accessToken, refreshedToken);
      expect(refreshed?.refreshToken, 'ref-2');
    });
  });
}
