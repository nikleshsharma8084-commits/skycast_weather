import 'package:material_ui/material_ui.dart';

/// Broad visual category used by illustrations and atmospheric backgrounds.
enum WeatherVisualType {
  clearDay,
  clearNight,
  partlyCloudyDay,
  partlyCloudyNight,
  cloudy,
  fog,
  drizzle,
  rain,
  heavyRain,
  snow,
  thunderstorm,
}

/// Human-readable metadata for a WMO weather code returned by Open-Meteo.
class WeatherConditionInfo {
  const WeatherConditionInfo({
    required this.label,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.visualType,
  });

  final String label;
  final String description;
  final IconData icon;
  final Color accentColor;
  final WeatherVisualType visualType;
}

/// Maps Open-Meteo WMO weather interpretation codes to icons, labels, and visuals.
class WeatherCodeMapper {
  WeatherCodeMapper._();

  static WeatherConditionInfo map(int code, {bool isDay = true}) {
    switch (code) {
      case 0:
        return WeatherConditionInfo(
          label: isDay ? 'Clear Sky' : 'Clear Night',
          description: isDay
              ? 'Bright sunshine with clear skies.'
              : 'Calm, clear sky under the stars.',
          icon: isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
          accentColor: isDay
              ? const Color(0xFFFFC857)
              : const Color(0xFF90CAF9),
          visualType: isDay
              ? WeatherVisualType.clearDay
              : WeatherVisualType.clearNight,
        );
      case 1:
        return WeatherConditionInfo(
          label: 'Mainly Clear',
          description: 'Mostly clear with just a few drifting clouds.',
          icon: isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
          accentColor: isDay
              ? const Color(0xFFFFD166)
              : const Color(0xFF9BBFF5),
          visualType: isDay
              ? WeatherVisualType.partlyCloudyDay
              : WeatherVisualType.partlyCloudyNight,
        );
      case 2:
        return WeatherConditionInfo(
          label: 'Partly Cloudy',
          description: 'Scattered clouds with gentle breaks in the sky.',
          icon: Icons.cloud_queue_rounded,
          accentColor: isDay
              ? const Color(0xFF81D4FA)
              : const Color(0xFF90A4AE),
          visualType: isDay
              ? WeatherVisualType.partlyCloudyDay
              : WeatherVisualType.partlyCloudyNight,
        );
      case 3:
        return const WeatherConditionInfo(
          label: 'Overcast',
          description: 'A continuous blanket of soft clouds overhead.',
          icon: Icons.cloud_rounded,
          accentColor: Color(0xFF90A4AE),
          visualType: WeatherVisualType.cloudy,
        );
      case 45:
      case 48:
        return const WeatherConditionInfo(
          label: 'Foggy',
          description: 'Reduced visibility due to low mist or fog.',
          icon: Icons.foggy,
          accentColor: Color(0xFFB0BEC5),
          visualType: WeatherVisualType.fog,
        );
      case 51:
      case 53:
      case 55:
        return const WeatherConditionInfo(
          label: 'Drizzle',
          description: 'Light, steady drizzle moving across the area.',
          icon: Icons.grain_rounded,
          accentColor: Color(0xFF64B5F6),
          visualType: WeatherVisualType.drizzle,
        );
      case 56:
      case 57:
        return const WeatherConditionInfo(
          label: 'Freezing Drizzle',
          description: 'Chilly drizzle that may freeze on exposed surfaces.',
          icon: Icons.ac_unit_rounded,
          accentColor: Color(0xFF80DEEA),
          visualType: WeatherVisualType.drizzle,
        );
      case 61:
      case 63:
        return const WeatherConditionInfo(
          label: 'Rain',
          description: 'Steady rainfall — keep an umbrella handy.',
          icon: Icons.umbrella_rounded,
          accentColor: Color(0xFF4FC3F7),
          visualType: WeatherVisualType.rain,
        );
      case 65:
        return const WeatherConditionInfo(
          label: 'Heavy Rain',
          description: 'Strong rainfall expected with slick roads.',
          icon: Icons.water_drop_rounded,
          accentColor: Color(0xFF29B6F6),
          visualType: WeatherVisualType.heavyRain,
        );
      case 66:
      case 67:
        return const WeatherConditionInfo(
          label: 'Freezing Rain',
          description: 'Cold rain turning icy upon contact.',
          icon: Icons.severe_cold_rounded,
          accentColor: Color(0xFF80DEEA),
          visualType: WeatherVisualType.rain,
        );
      case 71:
      case 73:
      case 75:
      case 77:
        return WeatherConditionInfo(
          label: snowLabel(code),
          description: 'Crisp wintry air with falling snow.',
          icon: Icons.ac_unit_rounded,
          accentColor: const Color(0xFFE1F5FE),
          visualType: WeatherVisualType.snow,
        );
      case 80:
      case 81:
        return const WeatherConditionInfo(
          label: 'Rain Showers',
          description: 'Passing rain showers with brief dry spells.',
          icon: Icons.water_drop_outlined,
          accentColor: Color(0xFF4FC3F7),
          visualType: WeatherVisualType.rain,
        );
      case 82:
        return const WeatherConditionInfo(
          label: 'Violent Showers',
          description: 'Intense bursts of rain and gusty winds.',
          icon: Icons.thunderstorm_rounded,
          accentColor: Color(0xFF29B6F6),
          visualType: WeatherVisualType.heavyRain,
        );
      case 85:
      case 86:
        return const WeatherConditionInfo(
          label: 'Snow Showers',
          description: 'Intermittent bursts of snowfall.',
          icon: Icons.cloudy_snowing,
          accentColor: Color(0xFFE1F5FE),
          visualType: WeatherVisualType.snow,
        );
      case 95:
        return const WeatherConditionInfo(
          label: 'Thunderstorm',
          description: 'Electrical storm activity with rain and thunder.',
          icon: Icons.thunderstorm_rounded,
          accentColor: Color(0xFFFFB74D),
          visualType: WeatherVisualType.thunderstorm,
        );
      case 96:
      case 99:
        return const WeatherConditionInfo(
          label: 'Thunderstorm & Hail',
          description: 'Severe storm potential with hail — stay indoors.',
          icon: Icons.flash_on_rounded,
          accentColor: Color(0xFFFF8A65),
          visualType: WeatherVisualType.thunderstorm,
        );
      default:
        return WeatherConditionInfo(
          label: 'Unknown',
          description: 'Weather data reported an unrecognized condition code.',
          icon: isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded,
          accentColor: const Color(0xFF64B5F6),
          visualType: WeatherVisualType.cloudy,
        );
    }
  }

  /// Returns a refined label for snow codes so 71/73/75/77 differ clearly.
  static String snowLabel(int code) {
    switch (code) {
      case 71:
        return 'Light Snow';
      case 73:
        return 'Snowfall';
      case 75:
        return 'Heavy Snow';
      case 77:
        return 'Snow Grains';
      default:
        return 'Snowfall';
    }
  }
}
