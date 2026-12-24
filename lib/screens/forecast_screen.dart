import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/unit_converter.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/daily_weather_model.dart';
import '../providers/weather_provider.dart';

/// Detailed 7-day forecast screen with expandable daily metrics.
class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  int _expandedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final weather = provider.weather;
    final colors = context.skyColors;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient(isDark: context.isDarkMode),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('7-Day Forecast'),
              if (weather != null)
                Text(
                  weather.location.fullName,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.subtleText, letterSpacing: 0.2),
                ),
            ],
          ),
        ),
        body: SafeArea(
          child: weather == null || weather.daily.isEmpty
              ? const Center(child: Text('No forecast data loaded yet.'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      itemCount: weather.daily.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final day = weather.daily[index];
                        return _ExpandableDayCard(
                          day: day,
                          isToday: index == 0,
                          isExpanded: _expandedIndex == index,
                          temperatureUnit: provider.temperatureUnit,
                          windUnit: provider.windUnit,
                          onTap: () {
                            setState(() {
                              _expandedIndex = _expandedIndex == index
                                  ? -1
                                  : index;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ExpandableDayCard extends StatelessWidget {
  const _ExpandableDayCard({
    required this.day,
    required this.isToday,
    required this.isExpanded,
    required this.temperatureUnit,
    required this.windUnit,
    required this.onTap,
  });

  final DailyWeather day;
  final bool isToday;
  final bool isExpanded;
  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windUnit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final condition = WeatherCodeMapper.map(day.weatherCode, isDay: true);
    final colors = context.skyColors;
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isExpanded ? colors.cardElevated : colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isExpanded
              ? theme.colorScheme.primary.withValues(alpha: 0.4)
              : colors.cardBorder,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: condition.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        condition.icon,
                        color: condition.accentColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormatter.formatDayFull(
                              day.date,
                              isToday: isToday,
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${DateFormatter.formatMonthDay(day.date)} • ${condition.label}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12.8,
                              color: colors.subtleText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          UnitConverter.formatTemperature(
                            day.tempMax,
                            temperatureUnit,
                          ),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          UnitConverter.formatTemperature(
                            day.tempMin,
                            temperatureUnit,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            color: colors.subtleText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 240),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),
                      Divider(height: 1, color: colors.divider),
                      const SizedBox(height: 14),
                      Text(
                        condition.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _MiniDetail(
                            icon: Icons.water_drop_outlined,
                            label: 'Rain chance',
                            value: '${day.precipitationProbabilityMax}%',
                          ),
                          _MiniDetail(
                            icon: Icons.umbrella_outlined,
                            label: 'Precipitation',
                            value:
                                '${day.precipitationSum.toStringAsFixed(1)} mm',
                          ),
                          _MiniDetail(
                            icon: Icons.air_rounded,
                            label: 'Max wind',
                            value: UnitConverter.formatWindSpeed(
                              day.windSpeedMax,
                              windUnit,
                            ),
                          ),
                          _MiniDetail(
                            icon: Icons.wb_sunny_outlined,
                            label: 'UV max',
                            value:
                                '${day.uvIndexMax.round()} (${UnitConverter.uvCategory(day.uvIndexMax)})',
                          ),
                          _MiniDetail(
                            icon: Icons.wb_twilight_rounded,
                            label: 'Sunrise',
                            value: DateFormatter.formatTime(day.sunrise),
                          ),
                          _MiniDetail(
                            icon: Icons.nights_stay_outlined,
                            label: 'Sunset',
                            value: DateFormatter.formatTime(day.sunset),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniDetail extends StatelessWidget {
  const _MiniDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.divider,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(fontSize: 10.5),
                ),
                Text(
                  value,
                  style: theme.textTheme.labelLarge?.copyWith(fontSize: 12.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
