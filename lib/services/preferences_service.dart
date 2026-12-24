import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/unit_converter.dart';
import '../models/location_model.dart';

/// Snapshot of all persisted user preferences loaded in a single pass.
class StoredPreferences {
  const StoredPreferences({
    required this.temperatureUnit,
    required this.windUnit,
    required this.pressureUnit,
    required this.themeMode,
    required this.recentLocations,
    this.lastLocation,
  });

  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windUnit;
  final PressureUnit pressureUnit;
  final ThemeMode themeMode;
  final List<WeatherLocation> recentLocations;
  final WeatherLocation? lastLocation;
}

/// Persists user settings (units, theme) and recent/last selected locations locally.
class PreferencesService {
  /// Loads all saved preferences from a single `SharedPreferences` lookup
  /// to reduce startup latency on web and mobile.
  Future<StoredPreferences> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final rawTemp = prefs.getString(AppConstants.prefTempUnit);
    final tempUnit = rawTemp == TemperatureUnit.fahrenheit.name
        ? TemperatureUnit.fahrenheit
        : TemperatureUnit.celsius;

    final rawWind = prefs.getString(AppConstants.prefWindUnit);
    final windUnit = WindSpeedUnit.values.firstWhere(
      (e) => e.name == rawWind,
      orElse: () => WindSpeedUnit.kmh,
    );

    final rawPressure = prefs.getString(AppConstants.prefPressureUnit);
    final pressureUnit = rawPressure == PressureUnit.inHg.name
        ? PressureUnit.inHg
        : PressureUnit.hpa;

    final themeMode = _parseThemeMode(
      prefs.getString(AppConstants.prefThemeMode),
    );
    final recentLocations = _parseRecentLocations(
      prefs.getStringList(AppConstants.prefRecentLocations),
    );
    final lastLocation = _parseLocation(
      prefs.getString(AppConstants.prefLastLocation),
    );

    return StoredPreferences(
      temperatureUnit: tempUnit,
      windUnit: windUnit,
      pressureUnit: pressureUnit,
      themeMode: themeMode,
      recentLocations: recentLocations,
      lastLocation: lastLocation,
    );
  }

  Future<TemperatureUnit> loadTemperatureUnit() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefTempUnit);
    return raw == TemperatureUnit.fahrenheit.name
        ? TemperatureUnit.fahrenheit
        : TemperatureUnit.celsius;
  }

  Future<void> saveTemperatureUnit(TemperatureUnit unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefTempUnit, unit.name);
  }

  Future<WindSpeedUnit> loadWindUnit() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefWindUnit);
    return WindSpeedUnit.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => WindSpeedUnit.kmh,
    );
  }

  Future<void> saveWindUnit(WindSpeedUnit unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefWindUnit, unit.name);
  }

  Future<PressureUnit> loadPressureUnit() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefPressureUnit);
    return raw == PressureUnit.inHg.name ? PressureUnit.inHg : PressureUnit.hpa;
  }

  Future<void> savePressureUnit(PressureUnit unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefPressureUnit, unit.name);
  }

  /// Returns Dark Mode only when the user explicitly saved `'dark'`.
  /// Defaults to Light Mode for first-time visitors and ignores OS theme.
  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return _parseThemeMode(prefs.getString(AppConstants.prefThemeMode));
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    await prefs.setString(AppConstants.prefThemeMode, normalized.name);
  }

  Future<WeatherLocation?> loadLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    return _parseLocation(prefs.getString(AppConstants.prefLastLocation));
  }

  Future<void> saveLastLocation(WeatherLocation location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefLastLocation,
      jsonEncode(location.toStorageJson()),
    );
  }

  Future<List<WeatherLocation>> loadRecentLocations() async {
    final prefs = await SharedPreferences.getInstance();
    return _parseRecentLocations(
      prefs.getStringList(AppConstants.prefRecentLocations),
    );
  }

  Future<void> saveRecentLocations(List<WeatherLocation> locations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = locations
        .take(AppConstants.maxRecentLocations)
        .map((e) => jsonEncode(e.toStorageJson()))
        .toList(growable: false);
    await prefs.setStringList(AppConstants.prefRecentLocations, encoded);
  }

  ThemeMode _parseThemeMode(String? raw) {
    return raw == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  WeatherLocation? _parseLocation(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return WeatherLocation.fromStorageJson(decoded);
    } catch (_) {
      return null;
    }
  }

  List<WeatherLocation> _parseRecentLocations(List<String>? rawList) {
    if (rawList == null) return const [];
    final items = <WeatherLocation>[];
    for (final raw in rawList) {
      final loc = _parseLocation(raw);
      if (loc != null) items.add(loc);
    }
    return items;
  }
}
