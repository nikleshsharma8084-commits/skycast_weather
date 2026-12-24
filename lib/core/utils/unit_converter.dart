/// Preferred temperature unit for display.
enum TemperatureUnit { celsius, fahrenheit }

/// Preferred wind speed unit for display.
enum WindSpeedUnit { kmh, mph, ms }

/// Preferred atmospheric pressure unit for display.
enum PressureUnit { hpa, inHg }

/// Pure helper utilities for converting and formatting meteorological measurements.
/// All source data from Open-Meteo is requested in metric units (°C, km/h, hPa, m).
class UnitConverter {
  UnitConverter._();

  static double convertTemperature(double celsius, TemperatureUnit unit) {
    return unit == TemperatureUnit.fahrenheit
        ? (celsius * 9 / 5) + 32
        : celsius;
  }

  static String formatTemperature(
    double celsius,
    TemperatureUnit unit, {
    bool showUnit = false,
  }) {
    final value = convertTemperature(celsius, unit).round();
    if (!showUnit) return '$value°';
    return unit == TemperatureUnit.fahrenheit ? '$value°F' : '$value°C';
  }

  static String tempUnitLabel(TemperatureUnit unit) =>
      unit == TemperatureUnit.fahrenheit ? '°F' : '°C';

  static double convertWindSpeed(double kmh, WindSpeedUnit unit) {
    switch (unit) {
      case WindSpeedUnit.kmh:
        return kmh;
      case WindSpeedUnit.mph:
        return kmh * 0.621371;
      case WindSpeedUnit.ms:
        return kmh / 3.6;
    }
  }

  static String windUnitLabel(WindSpeedUnit unit) {
    switch (unit) {
      case WindSpeedUnit.kmh:
        return 'km/h';
      case WindSpeedUnit.mph:
        return 'mph';
      case WindSpeedUnit.ms:
        return 'm/s';
    }
  }

  static String formatWindSpeed(double kmh, WindSpeedUnit unit) {
    final value = convertWindSpeed(kmh, unit);
    final decimals = unit == WindSpeedUnit.ms ? 1 : 0;
    return '${value.toStringAsFixed(decimals)} ${windUnitLabel(unit)}';
  }

  static String formatPressure(double hpa, PressureUnit unit) {
    if (unit == PressureUnit.inHg) {
      return '${(hpa * 0.02953).toStringAsFixed(2)} inHg';
    }
    return '${hpa.round()} hPa';
  }

  static String pressureUnitLabel(PressureUnit unit) =>
      unit == PressureUnit.inHg ? 'inHg' : 'hPa';

  static String formatVisibility(double meters) {
    if (meters >= 1000) {
      final km = meters / 1000;
      return km >= 10 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }

  static String windDirectionLabel(double degrees) {
    const directions = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final normalized = ((degrees % 360) + 360) % 360;
    final index = ((normalized + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }

  static String uvCategory(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very High';
    return 'Extreme';
  }

  static String uvAdvice(double uv) {
    if (uv < 3) return 'Minimal protection needed';
    if (uv < 6) return 'Wear sunglasses & SPF 30+';
    if (uv < 8) return 'Seek shade near midday';
    if (uv < 11) return 'Extra protection essential';
    return 'Avoid direct midday sun';
  }

  static String humidityComfort(int humidity) {
    if (humidity < 30) return 'Dry air';
    if (humidity <= 60) return 'Comfortable';
    if (humidity <= 75) return 'Moderately humid';
    return 'Very humid';
  }

  static String pressureTrendLabel(double hpa) {
    if (hpa < 1000) return 'Low pressure';
    if (hpa > 1022) return 'High pressure';
    return 'Normal range';
  }

  static String aqiLabel(int usAqi) {
    if (usAqi <= 50) return 'Good';
    if (usAqi <= 100) return 'Moderate';
    if (usAqi <= 150) return 'Sensitive';
    if (usAqi <= 200) return 'Unhealthy';
    if (usAqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  static String aqiDescription(int usAqi) {
    if (usAqi <= 50) {
      return 'Air quality is clean and ideal for outdoor activity.';
    }
    if (usAqi <= 100) return 'Acceptable air quality for most people.';
    if (usAqi <= 150) {
      return 'Sensitive groups should limit prolonged outdoor exertion.';
    }
    if (usAqi <= 200) {
      return 'Reduce heavy outdoor activity if experiencing symptoms.';
    }
    return 'Avoid prolonged outdoor exposure whenever possible.';
  }
}
