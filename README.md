# SkyCast Weather

A modern, minimal Flutter weather application powered by **Open-Meteo** free weather, geocoding, and air quality APIs (no API key required).

## Features

- **Automatic GPS Location & Permission Recovery**: Detects your current city via `geolocator`, reverse-geocodes via `geocoding`, and guides you if GPS is disabled, denied, or permanently denied.
- **City Search**: Debounced search backed by the Open-Meteo Geocoding API with recent cities history and quick-pick popular cities.
- **Current Weather**: Animated vector weather illustrations, temperature, feels-like, condition label & description, daily high/low, humidity, wind speed & compass direction, pressure, visibility, UV index, and cloud cover.
- **24-Hour & 7-Day Forecasts**: Horizontally scrollable hourly strip anchored to the selected city's local time, plus a 7-day forecast with gradient temperature range bars and an expandable detailed forecast screen.
- **Additional Insights**: Custom-painted Sunrise & Sunset daylight arc, live US Air Quality Index (PM2.5, PM10, O₃, NO₂), and transparent Forecast Advisories derived from live readings (thunderstorms, heavy rain/snow, high UV, strong gusts, heat/freeze, poor AQI).
- **Light, Dark & System Themes**: Deep atmospheric nocturnal dark theme and crisp light theme with persistent unit preferences (°C/°F, km/h/mph/m/s, hPa/inHg).

## Project Structure

```text
lib/
  main.dart
  core/
    app_theme.dart
    constants/
      api_constants.dart
      app_constants.dart
    utils/
      date_formatter.dart
      unit_converter.dart
      weather_code_mapper.dart
  models/
    air_quality_model.dart
    daily_weather_model.dart
    hourly_weather_model.dart
    location_model.dart
    weather_alert_model.dart
    weather_model.dart
  providers/
    weather_provider.dart
  screens/
    forecast_screen.dart
    home_screen.dart
    search_screen.dart
    settings_screen.dart
  services/
    geocoding_service.dart
    location_service.dart
    preferences_service.dart
    weather_service.dart
  widgets/
    air_quality_card.dart
    current_weather_card.dart
    daily_forecast.dart
    hourly_forecast.dart
    location_header.dart
    skeleton_loader.dart
    sun_path_card.dart
    weather_alert_banner.dart
    weather_details.dart
    weather_illustration.dart
```

## Notes for Flutter 3.50.4 / Dart 3.14.4

- This project uses `package:material_ui/material_ui.dart` (required by `material_ui: ^1.1.0`, since `package:flutter/material.dart` is deprecated in Flutter 3.47+).
- State management uses `provider` (`ChangeNotifierProvider<WeatherProvider>`).
- On Windows desktop builds, Flutter plugins require **Developer Mode** (`start ms-settings:developers`) for symlink support. Android and web builds do not require it.

## Commands

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter build apk --debug
```
