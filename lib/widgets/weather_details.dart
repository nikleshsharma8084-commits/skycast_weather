import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/unit_converter.dart';
import '../models/weather_model.dart';

/// Responsive 2-column grid of detailed meteorological metrics.
class WeatherDetailsGrid extends StatelessWidget {
  const WeatherDetailsGrid({
    super.key,
    required this.weather,
    required this.windUnit,
    required this.pressureUnit,
    required this.temperatureUnit,
  });

  final WeatherData weather;
  final WindSpeedUnit windUnit;
  final PressureUnit pressureUnit;
  final TemperatureUnit temperatureUnit;

  @override
  Widget build(BuildContext context) {
    final uvColor = _uvColor(weather.uvIndex);
    final windDir = UnitConverter.windDirectionLabel(weather.windDirection);

    final tiles = <Widget>[
      _DetailMetricCard(
        icon: Icons.water_drop_outlined,
        label: 'HUMIDITY',
        value: '${weather.humidity}%',
        subtitle: UnitConverter.humidityComfort(weather.humidity),
        accent: const Color(0xFF56CCF2),
        footer: _ProgressBar(
          value: (weather.humidity / 100).clamp(0.0, 1.0),
          colors: const [Color(0xFF56CCF2), Color(0xFF2F80ED)],
        ),
      ),
      _DetailMetricCard(
        icon: Icons.air_rounded,
        label: 'WIND',
        value: UnitConverter.formatWindSpeed(weather.windSpeed, windUnit),
        subtitle: 'Direction $windDir (${weather.windDirection.round()}°)',
        accent: const Color(0xFF7AD7F0),
        trailing: Transform.rotate(
          angle: (weather.windDirection + 180) * math.pi / 180,
          child: Icon(
            Icons.navigation_rounded,
            size: 19,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        footer: Text(
          'Gusts ${UnitConverter.formatWindSpeed(weather.windGusts, windUnit)}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
      _DetailMetricCard(
        icon: Icons.speed_rounded,
        label: 'PRESSURE',
        value: UnitConverter.formatPressure(weather.pressure, pressureUnit),
        subtitle: UnitConverter.pressureTrendLabel(weather.pressure),
        accent: const Color(0xFF9C8CFF),
        footer: _ProgressBar(
          value: ((weather.pressure - 970) / 80).clamp(0.0, 1.0),
          colors: const [Color(0xFF7C8CFF), Color(0xFFB388FF)],
        ),
      ),
      _DetailMetricCard(
        icon: Icons.visibility_outlined,
        label: 'VISIBILITY',
        value: UnitConverter.formatVisibility(weather.visibilityMeters),
        subtitle: _visibilityLabel(weather.visibilityMeters),
        accent: const Color(0xFF64D8CB),
        footer: _ProgressBar(
          value: (weather.visibilityMeters / 20000).clamp(0.0, 1.0),
          colors: const [Color(0xFF4DD0E1), Color(0xFF80CBC4)],
        ),
      ),
      _DetailMetricCard(
        icon: Icons.wb_sunny_outlined,
        label: 'UV INDEX',
        value: weather.uvIndex.round().toString(),
        subtitle: UnitConverter.uvCategory(weather.uvIndex),
        accent: uvColor,
        footer: _ProgressBar(
          value: (weather.uvIndex / 11).clamp(0.0, 1.0),
          colors: const [
            Color(0xFF66BB6A),
            Color(0xFFFFD54F),
            Color(0xFFFF7043),
            Color(0xFFAB47BC),
          ],
        ),
      ),
      _DetailMetricCard(
        icon: Icons.cloud_outlined,
        label: 'CLOUD COVER',
        value: '${weather.cloudCover}%',
        subtitle: weather.precipitation > 0
            ? 'Rain ${weather.precipitation.toStringAsFixed(1)} mm'
            : 'No active precipitation',
        accent: const Color(0xFF90CAF9),
        footer: _ProgressBar(
          value: (weather.cloudCover / 100).clamp(0.0, 1.0),
          colors: const [Color(0xFF90CAF9), Color(0xFF5C6BC0)],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'Weather Details',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (var i = 0; i < tiles.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          if (i + 2 < tiles.length) const SizedBox(height: 12),
        ],
      ],
    );
  }

  static Color _uvColor(double uv) {
    if (uv < 3) return const Color(0xFF66BB6A);
    if (uv < 6) return const Color(0xFFFFD54F);
    if (uv < 8) return const Color(0xFFFFA726);
    if (uv < 11) return const Color(0xFFFF7043);
    return const Color(0xFFCE93D8);
  }

  static String _visibilityLabel(double meters) {
    if (meters >= 10000) return 'Crystal clear view';
    if (meters >= 5000) return 'Good visibility';
    if (meters >= 2000) return 'Moderate haze';
    return 'Low visibility';
  }
}

class _DetailMetricCard extends StatelessWidget {
  const _DetailMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    this.trailing,
    this.footer,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);

    return Container(
      height: 142,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?trailing,
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 12.2,
                  color: colors.subtleText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          if (footer != null) footer! else const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.colors});

  final double value;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final skyColors = context.skyColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 5,
        width: double.infinity,
        color: skyColors.divider,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.06, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ),
    );
  }
}
