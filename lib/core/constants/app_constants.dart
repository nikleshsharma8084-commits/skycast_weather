/// App-wide constants, keys, and default city suggestions for quick access.
class AppConstants {
  AppConstants._();

  static const String appName = 'SkyCast Weather';
  static const String appTagline = 'Precision forecasts, beautifully presented';
  static const String appVersion = '1.0.0';

  // SharedPreferences keys
  static const String prefTempUnit = 'temp_unit';
  static const String prefWindUnit = 'wind_unit';
  static const String prefPressureUnit = 'pressure_unit';
  static const String prefThemeMode = 'theme_mode';
  static const String prefLastLocation = 'last_location';
  static const String prefRecentLocations = 'recent_locations';

  static const int maxRecentLocations = 6;

  /// Real city coordinates offered strictly as quick-search shortcuts
  /// (selecting one always fetches live data from Open-Meteo).
  static const List<Map<String, dynamic>> quickCities = [
    {
      'name': 'London',
      'country': 'United Kingdom',
      'admin1': 'England',
      'latitude': 51.5072,
      'longitude': -0.1276,
    },
    {
      'name': 'New York',
      'country': 'United States',
      'admin1': 'New York',
      'latitude': 40.7128,
      'longitude': -74.0060,
    },
    {
      'name': 'Tokyo',
      'country': 'Japan',
      'admin1': 'Tokyo',
      'latitude': 35.6762,
      'longitude': 139.6503,
    },
    {
      'name': 'Mumbai',
      'country': 'India',
      'admin1': 'Maharashtra',
      'latitude': 19.0760,
      'longitude': 72.8777,
    },
    {
      'name': 'Sydney',
      'country': 'Australia',
      'admin1': 'New South Wales',
      'latitude': -33.8688,
      'longitude': 151.2093,
    },
    {
      'name': 'Paris',
      'country': 'France',
      'admin1': 'Île-de-France',
      'latitude': 48.8566,
      'longitude': 2.3522,
    },
  ];
}
