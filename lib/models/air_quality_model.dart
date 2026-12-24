/// Current air quality snapshot from the Open-Meteo Air Quality API.
class AirQualityData {
  const AirQualityData({
    required this.usAqi,
    this.europeanAqi,
    this.pm25,
    this.pm10,
    this.ozone,
    this.nitrogenDioxide,
  });

  final int usAqi;
  final int? europeanAqi;
  final double? pm25;
  final double? pm10;
  final double? ozone;
  final double? nitrogenDioxide;

  factory AirQualityData.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException(
        'Air quality response missing current block.',
      );
    }
    final usAqi = (current['us_aqi'] as num?)?.round();
    if (usAqi == null) {
      throw const FormatException('Air quality response missing US AQI value.');
    }
    return AirQualityData(
      usAqi: usAqi,
      europeanAqi: (current['european_aqi'] as num?)?.round(),
      pm25: (current['pm2_5'] as num?)?.toDouble(),
      pm10: (current['pm10'] as num?)?.toDouble(),
      ozone: (current['ozone'] as num?)?.toDouble(),
      nitrogenDioxide: (current['nitrogen_dioxide'] as num?)?.toDouble(),
    );
  }
}
