class AppConfig {
  AppConfig._();

  static const String appName = 'ForáneoGO';

  static const String apiBaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static bool get isConfigured {
    final uri = Uri.tryParse(apiBaseUrl);

    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.endsWith('.supabase.co') &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/') &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        supabaseKey.startsWith('sb_publishable_') &&
        supabaseKey.length > 'sb_publishable_'.length;
  }

  static const String configurationError =
      'La configuración de Supabase no está disponible o no es válida. '
      'Ejecuta la aplicación con --dart-define-from-file=env/dev.json.';
}
