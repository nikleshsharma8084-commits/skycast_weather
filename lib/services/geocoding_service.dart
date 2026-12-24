import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:geocoding/geocoding.dart' as geo;
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/location_model.dart';
import 'weather_service.dart';

/// Handles forward city search via Open-Meteo Geocoding API and
/// reverse geocoding from GPS coordinates to a readable city & country name.
class GeocodingService {
  GeocodingService({http.Client? client, geo.Geocoding? nativeGeocoding})
    : _client = client ?? http.Client(),
      _geocoding = nativeGeocoding;

  final http.Client _client;
  final geo.Geocoding? _geocoding;

  /// Searches cities matching [query] using Open-Meteo's free Geocoding API.
  Future<List<WeatherLocation>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = ApiConstants.geocodingUri(query: trimmed);
    try {
      final response = await _client
          .get(uri)
          .timeout(ApiConstants.requestTimeout);
      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'City search failed (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const [];
      }

      final results = decoded['results'];
      if (results is! List) return const [];

      final locations = <WeatherLocation>[];
      for (final item in results) {
        if (item is Map<String, dynamic>) {
          try {
            locations.add(WeatherLocation.fromGeocodingJson(item));
          } on FormatException {
            // Skip malformed entry gracefully while preserving valid results.
          }
        }
      }
      return locations;
    } on SocketException {
      throw const WeatherServiceException(
        'No internet connection. Please check your network.',
      );
    } on TimeoutException {
      throw const WeatherServiceException(
        'City search timed out. Please try again.',
      );
    } on http.ClientException {
      throw const WeatherServiceException(
        'Unable to search cities right now. Please try again.',
      );
    } on FormatException {
      throw const WeatherServiceException(
        'Received an invalid response from the city search service.',
      );
    }
  }

  /// Resolves latitude/longitude into a human-friendly [WeatherLocation].
  /// Uses the native OS geocoder when available and falls back safely to formatted coordinates.
  Future<WeatherLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final geocoder = _geocoding ?? geo.Geocoding();
      final placemarks = await geocoder.placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final city = _firstNonEmpty([
          place.locality,
          place.subAdministrativeArea,
          place.administrativeArea,
          place.name,
        ]);
        final country = (place.country ?? '').trim();
        final region = (place.administrativeArea ?? '').trim();

        if (city != null) {
          return WeatherLocation(
            name: city,
            country: country,
            region: region.isEmpty ? null : region,
            latitude: latitude,
            longitude: longitude,
            isCurrentLocation: true,
          );
        }
      }
    } catch (_) {
      // On desktop/web or when OS geocoder is unavailable, fall back gracefully.
    }

    return WeatherLocation(
      name: 'Current Location',
      country:
          '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°',
      latitude: latitude,
      longitude: longitude,
      isCurrentLocation: true,
    );
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final value in candidates) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  void dispose() {
    _client.close();
  }
}
