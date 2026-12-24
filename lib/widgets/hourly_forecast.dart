import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/unit_converter.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/hourly_weather_model.dart';

/// Horizontally scrollable 24-hour forecast section highlighting "Now".
class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.hourly,
    required this.temperatureUnit,
    this.onSeeAllTap,
  });

  final List<HourlyWeather> hourly;
  final TemperatureUnit temperatureUnit;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);

    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 7),
                  Text('Next 24 Hours', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  if (onSeeAllTap != null)
                    InkWell(
                      onTap: onSeeAllTap,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '7-Day',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                fontSize: 12.5,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: hourly.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = hourly[index];
                  final isNow = index == 0;
                  final condition = WeatherCodeMapper.map(
                    item.weatherCode,
                    isDay: item.isDay,
                  );
                  return _HourlyTile(
                    timeLabel: DateFormatter.formatHour(
                      item.time,
                      isNow: isNow,
                    ),
                    temperatureLabel: UnitConverter.formatTemperature(
                      item.temperature,
                      temperatureUnit,
                    ),
                    precipProbability: item.precipitationProbability,
                    icon: condition.icon,
                    accentColor: condition.accentColor,
                    isNow: isNow,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HourlyTile extends StatelessWidget {
  const _HourlyTile({
    required this.timeLabel,
    required this.temperatureLabel,
    required this.precipProbability,
    required this.icon,
    required this.accentColor,
    required this.isNow,
  });

  final String timeLabel;
  final String temperatureLabel;
  final int precipProbability;
  final IconData icon;
  final Color accentColor;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.skyColors;

    return Container(
      width: 68,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        gradient: isNow
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.primary.withValues(alpha: 0.30),
                  theme.colorScheme.primary.withValues(alpha: 0.12),
                ],
              )
            : null,
        color: isNow ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNow
              ? theme.colorScheme.primary.withValues(alpha: 0.55)
              : colors.cardBorder.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            timeLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isNow ? theme.colorScheme.onSurface : colors.subtleText,
              fontWeight: isNow ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: accentColor),
              const SizedBox(height: 3),
              SizedBox(
                height: 14,
                child: precipProbability > 0
                    ? Text(
                        '$precipProbability%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF56CCF2),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          Text(
            temperatureLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: isNow ? FontWeight.w700 : FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
