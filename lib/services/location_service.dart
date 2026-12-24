import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Describes why GPS location retrieval could not complete so the UI can guide the user.
enum LocationFailureType {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

/// Structured exception thrown by [LocationService].
class LocationServiceException implements Exception {
  const LocationServiceException({required this.type, required this.message});

  final LocationFailureType type;
  final String message;

  @override
  String toString() => message;
}

/// Manages GPS permission requests and current coordinate retrieval via Geolocator.
class LocationService {
  const LocationService();

  /// Obtains the device's current GPS position while handling every permission state.
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        type: LocationFailureType.serviceDisabled,
        message: 'Location services are turned off. Enable GPS or search for a city manually.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(
          type: LocationFailureType.permissionDenied,
          message: 'Location permission was denied. Allow access to detect your local weather, or search for a city.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        type: LocationFailureType.permissionDeniedForever,
        message: 'Location permission is permanently denied. Open app settings to enable it, or search for a city.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } on TimeoutException {
      // Fallback to last known cached fix if GPS acquisition times out indoors.
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      throw const LocationServiceException(
        type: LocationFailureType.timeout,
        message: 'Timed out finding your location. Move near a window or search for your city.',
      );
    } on LocationServiceDisabledException {
      throw const LocationServiceException(
        type: LocationFailureType.serviceDisabled,
        message:
            'Location services were disabled. Turn on GPS or search manually.',
      );
    } catch (_) {
      throw const LocationServiceException(
        type: LocationFailureType.unavailable,
        message: 'Could not determine your GPS location right now. Try searching for a city.',
      );
    }
  }

  /// Opens the system app settings page (for permanently denied permissions).
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Opens the system location settings page (when GPS is turned off).
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
