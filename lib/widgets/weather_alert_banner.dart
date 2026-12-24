import 'package:material_ui/material_ui.dart';

import '../models/weather_alert_model.dart';

/// Displays practical forecast advisories derived from live Open-Meteo metrics.
class WeatherAlertBanner extends StatelessWidget {
  const WeatherAlertBanner({super.key, required this.advisories});

  final List<WeatherAdvisory> advisories;

  @override
  Widget build(BuildContext context) {
    if (advisories.isEmpty) return const SizedBox.shrink();

    final primary = advisories.first;
    final accent = switch (primary.severity) {
      AlertSeverity.high => const Color(0xFFFF7A59),
      AlertSeverity.moderate => const Color(0xFFFFC857),
      AlertSeverity.info => const Color(0xFF5AB8FF),
    };
    final icon = switch (primary.severity) {
      AlertSeverity.high => Icons.warning_amber_rounded,
      AlertSeverity.moderate => Icons.wb_incandescent_rounded,
      AlertSeverity.info => Icons.info_outline_rounded,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        primary.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontSize: 14.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Advisory',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  primary.message,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontSize: 13, height: 1.35),
                ),
                if (advisories.length > 1) ...[
                  const SizedBox(height: 6),
                  Text(
                    '+${advisories.length - 1} more forecast '
                    '${advisories.length == 2 ? 'notice' : 'notices'}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: accent),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
