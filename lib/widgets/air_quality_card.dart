import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/unit_converter.dart';
import '../models/air_quality_model.dart';

/// Displays live US AQI, pollutants, and health guidance from Open-Meteo Air Quality API.
class AirQualityCard extends StatelessWidget {
  const AirQualityCard({super.key, required this.airQuality});

  final AirQualityData airQuality;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);
    final statusColor = _aqiColor(airQuality.usAqi);
    final fraction = (airQuality.usAqi / 300).clamp(0.03, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.grain_rounded, size: 17, color: statusColor),
              const SizedBox(width: 8),
              Text('Air Quality', style: theme.textTheme.titleMedium),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  UnitConverter.aqiLabel(airQuality.usAqi),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${airQuality.usAqi}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'US AQI',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.subtleText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            UnitConverter.aqiDescription(airQuality.usAqi),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: colors.subtleText,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final markerX = (fraction * constraints.maxWidth - 6).clamp(
                0.0,
                constraints.maxWidth - 12,
              );
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 7,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF4ADE80),
                          Color(0xFFFACC15),
                          Color(0xFFFB923C),
                          Color(0xFFF87171),
                          Color(0xFFC084FC),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: markerX,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: statusColor, width: 2.5),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _PollutantChip(label: 'PM2.5', value: airQuality.pm25),
              const SizedBox(width: 8),
              _PollutantChip(label: 'PM10', value: airQuality.pm10),
              const SizedBox(width: 8),
              _PollutantChip(label: 'O₃', value: airQuality.ozone),
              const SizedBox(width: 8),
              _PollutantChip(label: 'NO₂', value: airQuality.nitrogenDioxide),
            ],
          ),
        ],
      ),
    );
  }

  static Color _aqiColor(int usAqi) {
    if (usAqi <= 50) return const Color(0xFF4ADE80);
    if (usAqi <= 100) return const Color(0xFFFACC15);
    if (usAqi <= 150) return const Color(0xFFFB923C);
    if (usAqi <= 200) return const Color(0xFFF87171);
    return const Color(0xFFC084FC);
  }
}

class _PollutantChip extends StatelessWidget {
  const _PollutantChip({required this.label, required this.value});

  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: colors.divider,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: 2),
            Text(
              value != null ? value!.toStringAsFixed(0) : '—',
              style: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
