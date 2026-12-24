/// Severity level for condition-based weather advisories derived from live forecast data.
enum AlertSeverity { info, moderate, high }

/// Represents a practical advisory derived strictly from live Open-Meteo forecast values.
///
/// Note: Open-Meteo's free forecast API does not distribute official government
/// weather warnings, so SkyCast labels these transparently as Forecast Advisories.
class WeatherAdvisory {
  const WeatherAdvisory({
    required this.title,
    required this.message,
    required this.severity,
  });

  final String title;
  final String message;
  final AlertSeverity severity;
}
