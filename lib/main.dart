import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/auth/jwt_auth_service.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JwtAuthService.instance.initialize();
  Object? startupError;
  if (AppConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
        accessToken: JwtAuthService.instance.validAccessToken,
      );
    } catch (error) {
      startupError = error;
    }
  }
  runApp(ProviderScope(child: UniClubApp(startupError: startupError)));
}
