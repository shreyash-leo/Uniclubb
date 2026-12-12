class AppConfig {
  AppConfig._();

  static const supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  static const authBaseUrl =
      String.fromEnvironment('AUTH_BASE_URL', defaultValue: '');

  static bool get isConfigured =>
      (supabaseUrl.startsWith('https://') ||
          supabaseUrl.startsWith('http://')) &&
      supabaseAnonKey.isNotEmpty;

  static bool get isAuthApiConfigured =>
      authBaseUrl.startsWith('https://') || authBaseUrl.startsWith('http://');
}
