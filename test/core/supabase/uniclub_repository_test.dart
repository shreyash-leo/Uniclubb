import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uniclub/core/auth/jwt_auth_service.dart';
import 'package:uniclub/core/supabase/uniclub_repository.dart';

String _sampleJwt(String sub) {
  final header = base64Url
      .encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})))
      .replaceAll('=', '');
  final exp = DateTime.now()
          .toUtc()
          .add(const Duration(hours: 1))
          .millisecondsSinceEpoch ~/
      1000;
  final payload = base64Url
      .encode(utf8.encode(jsonEncode({'sub': sub, 'exp': exp})))
      .replaceAll('=', '');
  return '$header.$payload.sig';
}

void main() {
  late UniClubRepository repository;
  late JwtAuthService authService;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    authService = JwtAuthService();
    repository = UniClubRepository(
      SupabaseClient('https://example.supabase.co', 'public-anon-key'),
      authService,
    );
  });

  test('empty event feed is available before the realtime query responds',
      () async {
    await expectLater(
      repository.upcomingEvents().first,
      completion(isEmpty),
    );
  });

  test('empty post feed is available before the realtime query responds',
      () async {
    await expectLater(
      repository.posts().first,
      completion(isEmpty),
    );
  });

  test('userId reports an authentication error instead of null assertion', () {
    expect(
      () => repository.userId,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('authenticated user'),
        ),
      ),
    );
  });

  test('userId returns sub claim from active JWT session', () async {
    await authService.signInWithToken(token: _sampleJwt('jwt-user-42'));
    expect(repository.userId, 'jwt-user-42');
  });
}
