/// إعدادات البيئة (dev / prod) عبر --dart-define بدون أي أسرار في الكود
enum AppEnvironment { dev, prod }

abstract final class AppConfig {
  static const String _envName = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://saerli-ly-production.up.railway.app',
  );

  static const String defaultAdminPhone = String.fromEnvironment(
    'ADMIN_PHONE',
    defaultValue: '+218910000000',
  );

  static const String defaultAdminWhatsapp = String.fromEnvironment(
    'ADMIN_WHATSAPP',
    defaultValue: '+218910000000',
  );

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static bool get hasGoogleMapsKey => googleMapsApiKey.isNotEmpty;

  static AppEnvironment get environment =>
      _envName == 'prod' ? AppEnvironment.prod : AppEnvironment.dev;

  static bool get isDev => environment == AppEnvironment.dev;
}
