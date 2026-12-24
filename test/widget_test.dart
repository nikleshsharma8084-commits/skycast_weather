import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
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

  WeatherProvider buildProvider(WeatherData data) => WeatherProvider(
    weatherService: _FakeWeatherService(data),
    geocodingService: _FakeGeocodingService(),
    locationService: const _FailingLocationService(
      LocationServiceException(
        type: LocationFailureType.permissionDeniedForever,
        message: 'Location permission is permanently denied. Open app settings to enable it, or search for a city.',
      ),
    ),
  );

  WeatherData buildFakeWeather() => WeatherData.fromOpenMeteoJson(
    json: buildSampleForecastPayload(),
    location: const WeatherLocation(
      name: 'Mumbai',
      country: 'India',
      region: 'Maharashtra',
      latitude: 19.076,
      longitude: 72.8777,
    ),
    airQuality: const AirQualityData(usAqi: 72, pm25: 20, pm10: 41),
  );

  testWidgets('Defaults to Light Mode even when OS/browser theme is Dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final provider = buildProvider(buildFakeWeather());
    await tester.pumpWidget(SkyCastApp(weatherProvider: provider));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(provider.themeMode, ThemeMode.light);
    expect(find.byTooltip('Switch to Dark Mode'), findsOneWidget);
  });

  testWidgets('Ignores legacy system theme preference and uses Light Mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'system'});
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final provider = buildProvider(buildFakeWeather());
    await tester.pumpWidget(SkyCastApp(weatherProvider: provider));
    await tester.pumpAndSettle();

    expect(provider.themeMode, ThemeMode.light);
  });

  testWidgets('Persists Dark Mode toggle and restores it on future launch', (
    tester,
  ) async {
    final provider1 = buildProvider(buildFakeWeather());
    await tester.pumpWidget(SkyCastApp(weatherProvider: provider1));
    await tester.pumpAndSettle();

    // Tap quick theme toggle button in the header
    await tester.tap(find.byTooltip('Switch to Dark Mode'));
    await tester.pumpAndSettle();

    expect(provider1.themeMode, ThemeMode.dark);
    expect(find.byTooltip('Switch to Light Mode'), findsOneWidget);

    // Simulate a fresh app launch restoring saved preferences
    final provider2 = buildProvider(buildFakeWeather());
    await tester.pumpWidget(
      KeyedSubtree(
        key: const ValueKey('relaunch'),
        child: SkyCastApp(weatherProvider: provider2),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(provider2.themeMode, ThemeMode.dark);
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  testWidgets(
    'Shows location recovery UI when permission is permanently denied',
    (tester) async {
      final provider = buildProvider(buildFakeWeather());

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
    final provider = buildProvider(buildFakeWeather());

    await tester.pumpWidget(SkyCastApp(weatherProvider: provider));
    await tester.pumpAndSettle();

    await provider.selectLocation(city);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.text('Partly Cloudy'), findsOneWidget);
    expect(find.text('Next 24 Hours'), findsOneWidget);

    // Open deferred Settings screen and verify Light/Dark switch + °F update
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Auto'), findsNothing);

    await tester.tap(find.text('°F'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('81'), findsOneWidget);
    expect(find.text('°F'), findsOneWidget);
  });
}
