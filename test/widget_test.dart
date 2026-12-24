import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast_weather/main.dart';
import 'package:skycast_weather/models/air_quality_model.dart';
import 'package:skycast_weather/models/location_model.dart';
import 'package:skycast_weather/models/weather_model.dart';
import 'package:skycast_weather/providers/weather_provider.dart';
import 'package:skycast_weather/services/geocoding_service.dart';
import 'package:skycast_weather/services/location_service.dart';
import 'package:skycast_weather/services/weather_service.dart';

import 'weather_parsing_test.dart';

class _FakeWeatherService extends WeatherService {
  _FakeWeatherService(this.data);
  final WeatherData data;

  @override
  Future<WeatherData> fetchWeather(WeatherLocation location) async =>
      data.copyWith(location: location);
}

class _FailingLocationService extends LocationService {
  const _FailingLocationService(this.error);
  final LocationServiceException error;

  @override
  Future<Position> getCurrentPosition() async => throw error;
}

class _FakeGeocodingService extends GeocodingService {
  @override
  Future<List<WeatherLocation>> searchCities(String query) async => const [
    WeatherLocation(
      name: 'Tokyo',
      country: 'Japan',
      latitude: 35.6762,
      longitude: 139.6503,
    ),
  ];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Shows location recovery UI when permission is permanently denied',
    (tester) async {
      final fakeWeather = WeatherData.fromOpenMeteoJson(
        json: buildSampleForecastPayload(),
        location: const WeatherLocation(
          name: 'Mumbai',
          country: 'India',
          latitude: 19.076,
          longitude: 72.8777,
        ),
      );
      final provider = WeatherProvider(
        weatherService: _FakeWeatherService(fakeWeather),
        geocodingService: _FakeGeocodingService(),
        locationService: const _FailingLocationService(
          LocationServiceException(
            type: LocationFailureType.permissionDeniedForever,
            message: 'Location permission is permanently denied. Open app settings to enable it, or search for a city.',
          ),
        ),
      );

      await tester.pumpWidget(SkyCastApp(weatherProvider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Location Access Needed'), findsOneWidget);
      expect(find.text('Search City'), findsOneWidget);
      expect(find.text('App Settings'), findsOneWidget);
    },
  );

  testWidgets('Renders live weather dashboard and updates unit from Settings', (
    tester,
  ) async {
    const city = WeatherLocation(
      name: 'Mumbai',
      country: 'India',
      region: 'Maharashtra',
      latitude: 19.076,
      longitude: 72.8777,
    );
    final fakeWeather = WeatherData.fromOpenMeteoJson(
      json: buildSampleForecastPayload(),
      location: city,
      airQuality: const AirQualityData(usAqi: 72, pm25: 20, pm10: 41),
    );

    final provider = WeatherProvider(
      weatherService: _FakeWeatherService(fakeWeather),
      geocodingService: _FakeGeocodingService(),
      locationService: const _FailingLocationService(
        LocationServiceException(
          type: LocationFailureType.permissionDenied,
          message: 'Denied',
        ),
      ),
    );

    await tester.pumpWidget(SkyCastApp(weatherProvider: provider));
    await tester.pumpAndSettle();

    // Load a real city via provider (simulating user selection)
    await provider.selectLocation(city);
    // Advance past AnimatedSwitcher (380ms) and entrance animations
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.text('Partly Cloudy'), findsOneWidget);
    expect(find.text('Next 24 Hours'), findsOneWidget);

    // Open Settings and switch to Fahrenheit to confirm instant update
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('°F'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // 27.4°C -> 81°F
    expect(find.text('81'), findsOneWidget);
    expect(find.text('°F'), findsOneWidget);
  });
}
