import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/unit_converter.dart';
import '../models/location_model.dart';

/// Persists user settings (units, theme) and recent/last selected locations locally.
class PreferencesService {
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

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefThemeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefThemeMode, mode.name);
  }

  Future<WeatherLocation?> loadLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefLastLocation);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return WeatherLocation.fromStorageJson(decoded);
    } catch (_) {
      return null;
    }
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
    final rawList = prefs.getStringList(AppConstants.prefRecentLocations);
    if (rawList == null) return const [];
    final items = <WeatherLocation>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        items.add(WeatherLocation.fromStorageJson(decoded));
      } catch (_) {
        // Ignore corrupt stored items.
      }
    }
    return items;
  }

  Future<void> saveRecentLocations(List<WeatherLocation> locations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = locations
        .take(AppConstants.maxRecentLocations)
        .map((e) => jsonEncode(e.toStorageJson()))
        .toList(growable: false);
    await prefs.setStringList(AppConstants.prefRecentLocations, encoded);
  }
}
