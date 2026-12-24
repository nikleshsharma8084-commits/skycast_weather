/// Endpoints and query constants for Open-Meteo free weather APIs.
/// No API key is required for non-commercial weather, geocoding, or air quality requests.
class ApiConstants {
  ApiConstants._();

  static const String forecastBaseUrl =
      'https://api.open-meteo.com/v1/forecast';
  static const String geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String airQualityBaseUrl =
      'https://air-quality-api.open-meteo.com/v1/air-quality';

  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration cacheFreshDuration = Duration(minutes: 10);

  static const String currentVariables =
      'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
      'precipitation,weather_code,cloud_cover,pressure_msl,surface_pressure,'
      'wind_speed_10m,wind_direction_10m,wind_gusts_10m';

  static const String hourlyVariables =
      'temperature_2m,relative_humidity_2m,apparent_temperature,'
      'precipitation_probability,precipitation,weather_code,visibility,'
      'wind_speed_10m,uv_index,is_day';

  static const String dailyVariables =
      'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,'
      'uv_index_max,precipitation_sum,precipitation_probability_max,'
      'wind_speed_10m_max';

  static const String airQualityVariables =
      'us_aqi,european_aqi,pm10,pm2_5,nitrogen_dioxide,ozone';

  /// Builds the Open-Meteo forecast URI for the given coordinates.
  static Uri forecastUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.parse(forecastBaseUrl).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current': currentVariables,
        'hourly': hourlyVariables,
        'daily': dailyVariables,
        'timezone': 'auto',
        'forecast_days': '7',
      },
    );
  }

  /// Builds the Open-Meteo geocoding search URI for a city name.
  static Uri geocodingUri({required String query, int count = 10}) {
    return Uri.parse(geocodingBaseUrl).replace(
      queryParameters: {
        'name': query.trim(),
        'count': '$count',
        'language': 'en',
        'format': 'json',
      },
    );
  }

  /// Builds the Open-Meteo air quality URI for the given coordinates.
  static Uri airQualityUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.parse(airQualityBaseUrl).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current': airQualityVariables,
        'timezone': 'auto',
      },
    );
  }
}
