/// Represents a geographic location selected by GPS or Open-Meteo geocoding search.
class WeatherLocation {
  const WeatherLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.region,
    this.isCurrentLocation = false,
  });

  final String name;
  final String country;
  final String? region;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  /// Short subtitle combining state/region and country without duplicates.
  String get subtitle {
    final parts = <String>[];
    if (region != null &&
        region!.trim().isNotEmpty &&
        region!.trim().toLowerCase() != name.trim().toLowerCase()) {
      parts.add(region!.trim());
    }
    if (country.trim().isNotEmpty) {
      parts.add(country.trim());
    }
    return parts.join(', ');
  }

  /// Display string like `Mumbai, India`.
  String get fullName =>
      country.trim().isEmpty ? name : '$name, ${country.trim()}';

  WeatherLocation copyWith({
    String? name,
    String? country,
    String? region,
    double? latitude,
    double? longitude,
    bool? isCurrentLocation,
  }) {
    return WeatherLocation(
      name: name ?? this.name,
      country: country ?? this.country,
      region: region ?? this.region,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
    );
  }

  factory WeatherLocation.fromGeocodingJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?)?.trim() ?? 'Unknown';
    final country = (json['country'] as String?)?.trim() ?? '';
    final admin1 = (json['admin1'] as String?)?.trim();
    final lat = (json['latitude'] as num?)?.toDouble();
    final lon = (json['longitude'] as num?)?.toDouble();
    if (lat == null || lon == null) {
      throw const FormatException('Geocoding result is missing coordinates.');
    }
    return WeatherLocation(
      name: name,
      country: country,
      region: admin1,
      latitude: lat,
      longitude: lon,
    );
  }

  factory WeatherLocation.fromStorageJson(Map<String, dynamic> json) {
    return WeatherLocation(
      name: (json['name'] as String?) ?? 'Unknown',
      country: (json['country'] as String?) ?? '',
      region: json['region'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isCurrentLocation: (json['isCurrentLocation'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toStorageJson() => {
    'name': name,
    'country': country,
    'region': region,
    'latitude': latitude,
    'longitude': longitude,
    'isCurrentLocation': isCurrentLocation,
  };

  /// Matches two locations by rounded coordinates (~1 km precision).
  bool isSamePlace(WeatherLocation other) {
    return (latitude - other.latitude).abs() < 0.01 &&
        (longitude - other.longitude).abs() < 0.01;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherLocation &&
          other.name == name &&
          other.country == country &&
          isSamePlace(other);

  @override
  int get hashCode => Object.hash(
    name,
    country,
    (latitude * 100).round(),
    (longitude * 100).round(),
  );
}
