import 'dart:math' as math;

import 'air_quality_model.dart';
import 'daily_weather_model.dart';
import 'hourly_weather_model.dart';
import 'location_model.dart';
import 'weather_alert_model.dart';

/// Complete weather dataset for a single location fetched from Open-Meteo.
class WeatherData {
  const WeatherData({
    required this.location,
    required this.currentTime,
    required this.fetchedAt,
    required this.timezone,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.weatherCode,
    required this.isDay,
    required this.windSpeed,
    required this.windDirection,
    required this.windGusts,
    required this.pressure,
    required this.cloudCover,
    required this.precipitation,
    required this.visibilityMeters,
    required this.uvIndex,
    required this.hourly,
    required this.daily,
    this.airQuality,
  });

  final WeatherLocation location;
  final DateTime currentTime;
  final DateTime fetchedAt;
  final String timezone;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final int weatherCode;
  final bool isDay;
  final double windSpeed;
  final double windDirection;
  final double windGusts;
  final double pressure;
  final int cloudCover;
  final double precipitation;
  final double visibilityMeters;
  final double uvIndex;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  final AirQualityData? airQuality;

  DailyWeather? get today => daily.isNotEmpty ? daily.first : null;
  double get todayMax => today?.tempMax ?? temperature;
  double get todayMin => today?.tempMin ?? temperature;
  DateTime? get sunrise => today?.sunrise;
  DateTime? get sunset => today?.sunset;

  /// Practical forecast advisories derived strictly from live Open-Meteo data.
  List<WeatherAdvisory> get advisories {
    final alerts = <WeatherAdvisory>[];

    if (weatherCode == 95 || weatherCode == 96 || weatherCode == 99) {
      alerts.add(
        const WeatherAdvisory(
          title: 'Thunderstorm Advisory',
          message: 'Active storm conditions are forecast. Avoid open areas and keep devices charged.',
          severity: AlertSeverity.high,
        ),
      );
    } else if (weatherCode == 65 || weatherCode == 82) {
      alerts.add(
        const WeatherAdvisory(
          title: 'Heavy Rain Advisory',
          message:
              'Heavy downpours may reduce visibility and cause slippery roads.',
          severity: AlertSeverity.moderate,
        ),
      );
    } else if (weatherCode == 75 || weatherCode == 86) {
      alerts.add(
        const WeatherAdvisory(
          title: 'Heavy Snow Advisory',
          message: 'Significant snowfall expected. Allow extra travel time.',
          severity: AlertSeverity.moderate,
        ),
      );
    }

    if (uvIndex >= 8) {
      alerts.add(
        WeatherAdvisory(
          title: 'Very High UV (${uvIndex.round()})',
          message: 'Strong ultraviolet radiation right now. Use SPF 30+, hat, and sunglasses.',
          severity: uvIndex >= 11 ? AlertSeverity.high : AlertSeverity.moderate,
        ),
      );
    }

    if (windGusts >= 55) {
      alerts.add(
        WeatherAdvisory(
          title: 'Strong Wind Gusts',
          message:
              'Gusts around ${windGusts.round()} km/h reported. Secure loose outdoor items.',
          severity: AlertSeverity.moderate,
        ),
      );
    }

    if (temperature >= 38) {
      alerts.add(
        const WeatherAdvisory(
          title: 'Extreme Heat Notice',
          message: 'High ambient temperatures. Stay hydrated and limit strenuous outdoor work.',
          severity: AlertSeverity.high,
        ),
      );
    } else if (temperature <= 0) {
      alerts.add(
        const WeatherAdvisory(
          title: 'Freezing Temperatures',
          message: 'Sub-freezing air temperature. Watch for black ice on roads and walkways.',
          severity: AlertSeverity.info,
        ),
      );
    }

    if (airQuality != null && airQuality!.usAqi > 150) {
      alerts.add(
        WeatherAdvisory(
          title: 'Poor Air Quality (AQI ${airQuality!.usAqi})',
          message: 'Air quality is currently unhealthy. Consider reducing outdoor exertion.',
          severity: AlertSeverity.moderate,
        ),
      );
    }

    return alerts;
  }

  WeatherData copyWith({
    WeatherLocation? location,
    AirQualityData? airQuality,
  }) {
    return WeatherData(
      location: location ?? this.location,
      currentTime: currentTime,
      fetchedAt: fetchedAt,
      timezone: timezone,
      temperature: temperature,
      feelsLike: feelsLike,
      humidity: humidity,
      weatherCode: weatherCode,
      isDay: isDay,
      windSpeed: windSpeed,
      windDirection: windDirection,
      windGusts: windGusts,
      pressure: pressure,
      cloudCover: cloudCover,
      precipitation: precipitation,
      visibilityMeters: visibilityMeters,
      uvIndex: uvIndex,
      hourly: hourly,
      daily: daily,
      airQuality: airQuality ?? this.airQuality,
    );
  }

  /// Parses an Open-Meteo `/v1/forecast` JSON payload with strict null/bounds validation.
  factory WeatherData.fromOpenMeteoJson({
    required Map<String, dynamic> json,
    required WeatherLocation location,
    AirQualityData? airQuality,
  }) {
    final current = json['current'] as Map<String, dynamic>?;
    final hourlyJson = json['hourly'] as Map<String, dynamic>?;
    final dailyJson = json['daily'] as Map<String, dynamic>?;

    if (current == null || hourlyJson == null || dailyJson == null) {
      throw const FormatException(
        'Weather response is missing required forecast sections.',
      );
    }

    final currentTimeStr = current['time'] as String?;
    final currentTime = currentTimeStr != null
        ? DateTime.tryParse(currentTimeStr) ?? DateTime.now()
        : DateTime.now();
    final timezone = (json['timezone'] as String?) ?? 'UTC';

    // Parse all hourly entries safely.
    final hourlyTimes = _readStringList(hourlyJson['time']);
    final hTemp = _readDoubleList(hourlyJson['temperature_2m']);
    final hApparent = _readDoubleList(hourlyJson['apparent_temperature']);
    final hHumidity = _readIntList(hourlyJson['relative_humidity_2m']);
    final hPrecipProb = _readIntList(hourlyJson['precipitation_probability']);
    final hPrecip = _readDoubleList(hourlyJson['precipitation']);
    final hCode = _readIntList(hourlyJson['weather_code']);
    final hVisibility = _readDoubleList(hourlyJson['visibility']);
    final hWind = _readDoubleList(hourlyJson['wind_speed_10m']);
    final hUv = _readDoubleList(hourlyJson['uv_index']);
    final hIsDay = _readIntList(hourlyJson['is_day']);

    final totalHours = hourlyTimes.length;
    final startHourIndex = _findCurrentHourIndex(hourlyTimes, currentTime);

    double currentVisibility = 10000;
    double currentUv = 0;
    if (startHourIndex < hVisibility.length) {
      currentVisibility = hVisibility[startHourIndex];
    }
    if (startHourIndex < hUv.length) {
      currentUv = hUv[startHourIndex];
    }

    final endHourIndex = math.min(totalHours, startHourIndex + 24);
    final hourlyList = <HourlyWeather>[];
    for (var i = startHourIndex; i < endHourIndex; i++) {
      final parsedTime = DateTime.tryParse(hourlyTimes[i]);
      if (parsedTime == null) continue;
      hourlyList.add(
        HourlyWeather(
          time: parsedTime,
          temperature: _atDouble(hTemp, i),
          apparentTemperature: _atDouble(hApparent, i),
          humidity: _atInt(hHumidity, i),
          precipitationProbability: _atInt(hPrecipProb, i),
          precipitation: _atDouble(hPrecip, i),
          weatherCode: _atInt(hCode, i),
          visibilityMeters: _atDouble(hVisibility, i, fallback: 10000),
          windSpeed: _atDouble(hWind, i),
          uvIndex: _atDouble(hUv, i),
          isDay: _atInt(hIsDay, i, fallback: 1) == 1,
        ),
      );
    }

    // Parse 7-day forecast entries safely.
    final dailyTimes = _readStringList(dailyJson['time']);
    final dCode = _readIntList(dailyJson['weather_code']);
    final dMax = _readDoubleList(dailyJson['temperature_2m_max']);
    final dMin = _readDoubleList(dailyJson['temperature_2m_min']);
    final dSunrise = _readStringList(dailyJson['sunrise']);
    final dSunset = _readStringList(dailyJson['sunset']);
    final dUvMax = _readDoubleList(dailyJson['uv_index_max']);
    final dPrecipSum = _readDoubleList(dailyJson['precipitation_sum']);
    final dPrecipProbMax = _readIntList(
      dailyJson['precipitation_probability_max'],
    );
    final dWindMax = _readDoubleList(dailyJson['wind_speed_10m_max']);

    final dailyList = <DailyWeather>[];
    final maxDays = math.min(dailyTimes.length, 7);
    for (var i = 0; i < maxDays; i++) {
      final date = DateTime.tryParse(dailyTimes[i]);
      if (date == null) continue;
      final sunrise = i < dSunrise.length
          ? DateTime.tryParse(dSunrise[i]) ??
                DateTime(date.year, date.month, date.day, 6)
          : DateTime(date.year, date.month, date.day, 6);
      final sunset = i < dSunset.length
          ? DateTime.tryParse(dSunset[i]) ??
                DateTime(date.year, date.month, date.day, 18)
          : DateTime(date.year, date.month, date.day, 18);

      dailyList.add(
        DailyWeather(
          date: date,
          weatherCode: _atInt(dCode, i),
          tempMax: _atDouble(dMax, i),
          tempMin: _atDouble(dMin, i),
          sunrise: sunrise,
          sunset: sunset,
          uvIndexMax: _atDouble(dUvMax, i),
          precipitationSum: _atDouble(dPrecipSum, i),
          precipitationProbabilityMax: _atInt(dPrecipProbMax, i),
          windSpeedMax: _atDouble(dWindMax, i),
        ),
      );
    }

    final currentTemp = (current['temperature_2m'] as num?)?.toDouble();
    if (currentTemp == null) {
      throw const FormatException(
        'Weather response is missing current temperature.',
      );
    }

    return WeatherData(
      location: location,
      currentTime: currentTime,
      fetchedAt: DateTime.now(),
      timezone: timezone,
      temperature: currentTemp,
      feelsLike:
          (current['apparent_temperature'] as num?)?.toDouble() ?? currentTemp,
      humidity: (current['relative_humidity_2m'] as num?)?.round() ?? 0,
      weatherCode: (current['weather_code'] as num?)?.round() ?? 0,
      isDay: ((current['is_day'] as num?)?.round() ?? 1) == 1,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      windDirection: (current['wind_direction_10m'] as num?)?.toDouble() ?? 0,
      windGusts: (current['wind_gusts_10m'] as num?)?.toDouble() ?? 0,
      pressure:
          (current['pressure_msl'] as num?)?.toDouble() ??
          (current['surface_pressure'] as num?)?.toDouble() ??
          1013,
      cloudCover: (current['cloud_cover'] as num?)?.round() ?? 0,
      precipitation: (current['precipitation'] as num?)?.toDouble() ?? 0,
      visibilityMeters: currentVisibility,
      uvIndex: currentUv,
      hourly: hourlyList,
      daily: dailyList,
      airQuality: airQuality,
    );
  }

  /// Finds the hourly index closest to the city's current local hour so the
  /// 24-hour strip always starts at "Now" regardless of device timezone.
  static int _findCurrentHourIndex(
    List<String> hourlyTimes,
    DateTime currentTime,
  ) {
    final target = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
      currentTime.hour,
    );
    for (var i = 0; i < hourlyTimes.length; i++) {
      final parsed = DateTime.tryParse(hourlyTimes[i]);
      if (parsed == null) continue;
      if (!parsed.isBefore(target)) {
        return i;
      }
    }
    return 0;
  }

  static List<String> _readStringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((e) => e?.toString() ?? '').toList(growable: false);
  }

  static List<double> _readDoubleList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((e) => e is num ? e.toDouble() : 0.0)
        .toList(growable: false);
  }

  static List<int> _readIntList(dynamic value) {
    if (value is! List) return const [];
    return value.map((e) => e is num ? e.round() : 0).toList(growable: false);
  }

  static double _atDouble(List<double> list, int index, {double fallback = 0}) {
    if (index < 0 || index >= list.length) return fallback;
    return list[index];
  }

  static int _atInt(List<int> list, int index, {int fallback = 0}) {
    if (index < 0 || index >= list.length) return fallback;
    return list[index];
  }
}
