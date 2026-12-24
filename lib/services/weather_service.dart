import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/air_quality_model.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';

/// User-friendly exception thrown when weather data cannot be fetched or parsed.
class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Fetches live weather forecasts and air quality from Open-Meteo.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Fetches the current, 24-hour, and 7-day forecast for [location],
  /// plus optional air quality data in parallel.
  /// Air quality failures degrade gracefully so the main forecast still loads.
  Future<WeatherData> fetchWeather(WeatherLocation location) async {
    final forecastUri = ApiConstants.forecastUri(
      latitude: location.latitude,
      longitude: location.longitude,
    );

    final airQualityFuture = _fetchAirQualitySafely(
      latitude: location.latitude,
      longitude: location.longitude,
    );

    final response = await _getWithErrorHandling(
      forecastUri,
      errorContext: 'weather forecast',
    );

    final decoded = _decodeJsonMap(response.body, 'weather forecast');
    final airQuality = await airQualityFuture;

    try {
      return WeatherData.fromOpenMeteoJson(
        json: decoded,
        location: location,
        airQuality: airQuality,
      );
    } on FormatException catch (e) {
      throw WeatherServiceException(
        'Received unexpected weather data: ${e.message}',
      );
    }
  }

  Future<AirQualityData?> _fetchAirQualitySafely({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = ApiConstants.airQualityUri(
        latitude: latitude,
        longitude: longitude,
      );
      final response = await _client
          .get(uri)
          .timeout(ApiConstants.requestTimeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      return AirQualityData.fromJson(decoded);
    } catch (_) {
      // Non-critical supplement — keep the forecast usable without AQI.
      return null;
    }
  }

  Future<http.Response> _getWithErrorHandling(
    Uri uri, {
    required String errorContext,
  }) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(ApiConstants.requestTimeout);
      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'Unable to load $errorContext (HTTP ${response.statusCode}). Please try again.',
        );
      }
      return response;
    } on SocketException {
      throw const WeatherServiceException(
        'No internet connection. Check your network and try again.',
      );
    } on TimeoutException {
      throw const WeatherServiceException(
        'The weather server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const WeatherServiceException(
        'Network error while connecting to Open-Meteo. Please try again.',
      );
    }
  }

  Map<String, dynamic> _decodeJsonMap(String body, String errorContext) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['error'] == true) {
          final reason = decoded['reason']?.toString() ?? 'Unknown API error.';
          throw WeatherServiceException(reason);
        }
        return decoded;
      }
      throw WeatherServiceException('Invalid $errorContext response format.');
    } on FormatException {
      throw WeatherServiceException('Could not read $errorContext response.');
    }
  }

  void dispose() {
    _client.close();
  }
}
