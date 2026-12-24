/// A single hour forecast entry from Open-Meteo `hourly` arrays.
class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.precipitationProbability,
    required this.precipitation,
    required this.weatherCode,
    required this.visibilityMeters,
    required this.windSpeed,
    required this.uvIndex,
    required this.isDay,
  });

  final DateTime time;
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final int precipitationProbability;
  final double precipitation;
  final int weatherCode;
  final double visibilityMeters;
  final double windSpeed;
  final double uvIndex;
  final bool isDay;
}
