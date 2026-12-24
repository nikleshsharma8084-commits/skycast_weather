import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skycast_weather/core/utils/unit_converter.dart';
import 'package:skycast_weather/core/utils/weather_code_mapper.dart';
import 'package:skycast_weather/models/air_quality_model.dart';
import 'package:skycast_weather/models/location_model.dart';
import 'package:skycast_weather/models/weather_model.dart';
import 'package:skycast_weather/services/geocoding_service.dart';
import 'package:skycast_weather/services/weather_service.dart';

Map<String, dynamic> buildSampleForecastPayload() {
  final hourlyTimes = List.generate(
    48,
    (i) => DateTime(2026, 12, 24, 0).add(Duration(hours: i)).toIso8601String(),
  );
  final dailyTimes = List.generate(
    7,
    (i) => '2026-12-${(24 + i).toString().padLeft(2, '0')}',
  );

  return {
    'timezone': 'Asia/Kolkata',
    'current': {
      'time': '2026-12-24T09:15',
      'temperature_2m': 27.4,
      'apparent_temperature': 29.1,
      'relative_humidity_2m': 64,
      'is_day': 1,
      'precipitation': 0.0,
      'weather_code': 2,
      'cloud_cover': 40,
      'pressure_msl': 1014.2,
      'wind_speed_10m': 14.5,
      'wind_direction_10m': 225,
      'wind_gusts_10m': 24.0,
    },
    'hourly': {
      'time': hourlyTimes,
      'temperature_2m': List.generate(48, (i) => 22.0 + (i % 10)),
      'apparent_temperature': List.generate(48, (i) => 23.0 + (i % 10)),
      'relative_humidity_2m': List.generate(48, (i) => 60),
      'precipitation_probability': List.generate(
        48,
        (i) => i % 2 == 0 ? 10 : 35,
      ),
      'precipitation': List.generate(48, (_) => 0.2),
      'weather_code': List.generate(48, (_) => 2),
      'visibility': List.generate(48, (_) => 10000),
      'wind_speed_10m': List.generate(48, (_) => 12.0),
      'uv_index': List.generate(48, (i) => i == 9 ? 6.5 : 3.0),
      'is_day': List.generate(48, (i) => (i % 24 >= 6 && i % 24 <= 18) ? 1 : 0),
    },
    'daily': {
      'time': dailyTimes,
      'weather_code': [2, 61, 0, 1, 3, 95, 0],
      'temperature_2m_max': [31.0, 29.0, 30.0, 32.0, 28.0, 27.0, 30.5],
      'temperature_2m_min': [22.0, 21.0, 20.5, 22.5, 21.0, 20.0, 21.5],
      'sunrise': dailyTimes.map((d) => '${d}T07:05').toList(),
      'sunset': dailyTimes.map((d) => '${d}T18:08').toList(),
      'uv_index_max': [7.0, 5.0, 8.0, 8.5, 4.0, 3.0, 7.2],
      'precipitation_sum': [0.0, 6.2, 0.0, 0.0, 1.4, 18.0, 0.0],
      'precipitation_probability_max': [10, 75, 5, 10, 40, 90, 5],
      'wind_speed_10m_max': [22.0, 28.0, 18.0, 20.0, 25.0, 45.0, 16.0],
    },
  };
}

void main() {
  const mumbai = WeatherLocation(
    name: 'Mumbai',
    country: 'India',
    region: 'Maharashtra',
    latitude: 19.076,
    longitude: 72.8777,
  );

  group('WeatherData parsing', () {
    test(
      'parses current, 24-hour slice from local hour, and 7-day forecast',
      () {
        final data = WeatherData.fromOpenMeteoJson(
          json: buildSampleForecastPayload(),
          location: mumbai,
          airQuality: const AirQualityData(usAqi: 82, pm25: 26, pm10: 48),
        );

        expect(data.temperature, 27.4);
        expect(data.feelsLike, 29.1);
        expect(data.humidity, 64);
        expect(data.hourly.length, 24);
        expect(data.hourly.first.time.hour, 9);
        expect(data.uvIndex, 6.5);
        expect(data.daily.length, 7);
        expect(data.todayMax, 31.0);
        expect(data.todayMin, 22.0);
        expect(data.airQuality?.usAqi, 82);
      },
    );

    test('derives advisories from severe storm and high UV readings', () {
      final payload = buildSampleForecastPayload();
      (payload['current'] as Map<String, dynamic>)['weather_code'] = 95;
      (payload['hourly'] as Map<String, dynamic>)['uv_index'] = List.generate(
        48,
        (_) => 9.0,
      );

      final data = WeatherData.fromOpenMeteoJson(
        json: payload,
        location: mumbai,
      );

      expect(data.advisories.length, 2);
      expect(data.advisories.first.title, 'Thunderstorm Advisory');
      expect(data.advisories.last.title, contains('Very High UV'));
    });

    test('throws FormatException when required sections are missing', () {
      expect(
        () => WeatherData.fromOpenMeteoJson(json: const {}, location: mumbai),
        throwsFormatException,
      );
    });
  });

  group('UnitConverter', () {
    test('converts temperatures, wind speed, pressure, and compass labels', () {
      expect(
        UnitConverter.formatTemperature(0, TemperatureUnit.fahrenheit),
        '32°',
      );
      expect(
        UnitConverter.formatTemperature(
          25,
          TemperatureUnit.celsius,
          showUnit: true,
        ),
        '25°C',
      );
      expect(UnitConverter.formatWindSpeed(36, WindSpeedUnit.ms), '10.0 m/s');
      expect(
        UnitConverter.formatPressure(1013.25, PressureUnit.hpa),
        '1013 hPa',
      );
      expect(
        UnitConverter.formatPressure(1013.25, PressureUnit.inHg),
        '29.92 inHg',
      );
      expect(UnitConverter.windDirectionLabel(0), 'N');
      expect(UnitConverter.windDirectionLabel(225), 'SW');
      expect(UnitConverter.aqiLabel(42), 'Good');
      expect(UnitConverter.aqiLabel(180), 'Unhealthy');
    });
  });

  group('WeatherCodeMapper & WeatherLocation', () {
    test('maps day vs night clear sky distinctly', () {
      final day = WeatherCodeMapper.map(0, isDay: true);
      final night = WeatherCodeMapper.map(0, isDay: false);
      expect(day.label, 'Clear Sky');
      expect(night.label, 'Clear Night');
      expect(WeatherCodeMapper.map(71).label, 'Light Snow');
      expect(WeatherCodeMapper.map(99).label, 'Thunderstorm & Hail');
    });

    test('deduplicates region name identical to city name', () {
      final loc = WeatherLocation.fromGeocodingJson({
        'name': 'Tokyo',
        'admin1': 'Tokyo',
        'country': 'Japan',
        'latitude': 35.6762,
        'longitude': 139.6503,
      });
      expect(loc.subtitle, 'Japan');
      expect(loc.fullName, 'Tokyo, Japan');
    });
  });

  group('Services with MockClient', () {
    test('WeatherService fetches forecast and tolerates AQI failure', () async {
      final mockClient = MockClient((request) async {
        if (request.url.host.contains('air-quality')) {
          return http.Response('Service unavailable', 503);
        }
        return http.Response(jsonEncode(buildSampleForecastPayload()), 200);
      });

      final service = WeatherService(client: mockClient);
      final result = await service.fetchWeather(mumbai);

      expect(result.location.name, 'Mumbai');
      expect(result.airQuality, isNull);
      expect(result.daily.length, 7);
    });

    test('WeatherService surfaces clear error on HTTP failure', () async {
      final mockClient = MockClient(
        (_) async => http.Response('Internal error', 500),
      );
      final service = WeatherService(client: mockClient);

      expect(
        () => service.fetchWeather(mumbai),
        throwsA(isA<WeatherServiceException>()),
      );
    });

    test(
      'GeocodingService returns parsed cities and ignores short queries',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'name': 'London',
                  'admin1': 'England',
                  'country': 'United Kingdom',
                  'latitude': 51.5072,
                  'longitude': -0.1276,
                },
              ],
            }),
            200,
          );
        });

        final service = GeocodingService(client: mockClient);
        expect(await service.searchCities('L'), isEmpty);
        final matches = await service.searchCities('London');
        expect(matches.length, 1);
        expect(matches.first.country, 'United Kingdom');
      },
    );
  });
}
