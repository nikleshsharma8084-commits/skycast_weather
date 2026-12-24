import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/unit_converter.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/weather_model.dart';
import 'weather_illustration.dart';

/// Prominent hero card showing the current temperature, illustration,
/// condition summary, feels-like, daily high/low, and freshness indicator.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.temperatureUnit,
  });

  final WeatherData weather;
  final TemperatureUnit temperatureUnit;

  @override
  Widget build(BuildContext context) {
    final condition = WeatherCodeMapper.map(
      weather.weatherCode,
      isDay: weather.isDay,
    );
    final colors = context.skyColors;
    final theme = Theme.of(context);

    final mainTemp = UnitConverter.convertTemperature(
      weather.temperature,
      temperatureUnit,
    ).round();
    final feelsLike = UnitConverter.formatTemperature(
      weather.feelsLike,
      temperatureUnit,
    );
    final high = UnitConverter.formatTemperature(
      weather.todayMax,
      temperatureUnit,
    );
    final low = UnitConverter.formatTemperature(
      weather.todayMin,
      temperatureUnit,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: context.isDarkMode
              ? [
                  condition.accentColor.withValues(alpha: 0.16),
                  colors.cardBackground,
                  colors.cardElevated,
                ]
              : [
                  condition.accentColor.withValues(alpha: 0.18),
                  colors.cardBackground,
                ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colors.cardBorder, width: 1.1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Text(
                            '$mainTemp',
                            key: ValueKey('$mainTemp-${temperatureUnit.name}'),
                            style: theme.textTheme.displayLarge,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            UnitConverter.tempUnitLabel(temperatureUnit),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w300,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      condition.label,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      condition.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.subtleText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              WeatherIllustration(visualType: condition.visualType, size: 122),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: colors.divider),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _SummaryPill(
                icon: Icons.thermostat_rounded,
                label: 'Feels like $feelsLike',
              ),
              _SummaryPill(
                icon: Icons.arrow_upward_rounded,
                label: 'H $high',
                accent: colors.tempHot,
              ),
              _SummaryPill(
                icon: Icons.arrow_downward_rounded,
                label: 'L $low',
                accent: colors.tempCold,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 13, color: colors.subtleText),
              const SizedBox(width: 5),
              Text(
                DateFormatter.formatUpdatedAgo(weather.fetchedAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.subtleText,
                  letterSpacing: 0.2,
                ),
              ),
              const Spacer(),
              Text(
                'Local ${DateFormatter.formatTime(weather.currentTime)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.subtleText,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label, this.accent});

  final IconData icon;
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final tint = accent ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: colors.chipBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tint),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
