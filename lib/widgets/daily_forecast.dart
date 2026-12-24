import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/unit_converter.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/daily_weather_model.dart';

/// Seven-day forecast card with week-scaled gradient temperature range bars.
class DailyForecastCard extends StatelessWidget {
  const DailyForecastCard({
    super.key,
    required this.daily,
    required this.temperatureUnit,
    this.onOpenForecastScreen,
  });

  final List<DailyWeather> daily;
  final TemperatureUnit temperatureUnit;
  final VoidCallback? onOpenForecastScreen;

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) return const SizedBox.shrink();

    final colors = context.skyColors;
    final theme = Theme.of(context);
    final weekMin = daily.map((d) => d.tempMin).reduce(math.min);
    final weekMax = daily.map((d) => d.tempMax).reduce(math.max);
    final span = math.max(1.0, weekMax - weekMin);

    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text('7-Day Forecast', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (onOpenForecastScreen != null)
                  InkWell(
                    onTap: onOpenForecastScreen,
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
                            'Details',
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
            const SizedBox(height: 12),
            for (var i = 0; i < daily.length; i++) ...[
              _DailyRow(
                day: daily[i],
                isToday: i == 0,
                weekMin: weekMin,
                span: span,
                temperatureUnit: temperatureUnit,
                onTap: onOpenForecastScreen,
              ),
              if (i < daily.length - 1)
                Divider(height: 1, color: colors.divider),
            ],
          ],
        ),
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.day,
    required this.isToday,
    required this.weekMin,
    required this.span,
    required this.temperatureUnit,
    this.onTap,
  });

  final DailyWeather day;
  final bool isToday;
  final double weekMin;
  final double span;
  final TemperatureUnit temperatureUnit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final condition = WeatherCodeMapper.map(day.weatherCode, isDay: true);
    final colors = context.skyColors;
    final theme = Theme.of(context);

    final startFraction = ((day.tempMin - weekMin) / span).clamp(0.0, 1.0);
    final endFraction = ((day.tempMax - weekMin) / span).clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Text(
                DateFormatter.formatDayShort(day.date, isToday: isToday),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            SizedBox(
              width: 34,
              child: Icon(
                condition.icon,
                size: 20,
                color: condition.accentColor,
              ),
            ),
            SizedBox(
              width: 38,
              child: day.precipitationProbabilityMax >= 15
                  ? Text(
                      '${day.precipitationProbabilityMax}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF56CCF2),
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            SizedBox(
              width: 36,
              child: Text(
                UnitConverter.formatTemperature(day.tempMin, temperatureUnit),
                textAlign: TextAlign.right,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.subtleText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final barLeft = startFraction * width;
                  final barWidth = math.max(
                    8.0,
                    (endFraction - startFraction) * width,
                  );
                  return Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: colors.divider,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: barLeft.clamp(0.0, width - barWidth),
                          width: barWidth,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.tempCold,
                                  colors.tempWarm,
                                  colors.tempHot,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 36,
              child: Text(
                UnitConverter.formatTemperature(day.tempMax, temperatureUnit),
                textAlign: TextAlign.right,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
