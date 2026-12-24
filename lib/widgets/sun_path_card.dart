import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/utils/date_formatter.dart';

/// Visualizes sunrise, sunset, and current daylight progress along a clean arc.
class SunPathCard extends StatelessWidget {
  const SunPathCard({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.localTime,
  });

  final DateTime sunrise;
  final DateTime sunset;
  final DateTime localTime;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);

    final totalDayMinutes = math.max(1, sunset.difference(sunrise).inMinutes);
    final elapsedMinutes = localTime.difference(sunrise).inMinutes;
    final progress = (elapsedMinutes / totalDayMinutes).clamp(0.0, 1.0);
    final isDaylight = localTime.isAfter(sunrise) && localTime.isBefore(sunset);

    final hours = totalDayMinutes ~/ 60;
    final mins = totalDayMinutes % 60;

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
              const Icon(
                Icons.wb_twilight_rounded,
                size: 17,
                color: Color(0xFFFFC857),
              ),
              const SizedBox(width: 8),
              Text('Sunrise & Sunset', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                '${hours}h ${mins}m daylight',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.subtleText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _SunArcPainter(
                progress: progress,
                isDaylight: isDaylight,
                trackColor: colors.divider,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SunEndpoint(
                icon: Icons.wb_sunny_outlined,
                label: 'Sunrise',
                time: DateFormatter.formatTime(sunrise),
                color: const Color(0xFFFFC857),
                crossAxisAlignment: CrossAxisAlignment.start,
              ),
              _SunEndpoint(
                icon: Icons.nights_stay_outlined,
                label: 'Sunset',
                time: DateFormatter.formatTime(sunset),
                color: const Color(0xFFFF9E7D),
                crossAxisAlignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SunEndpoint extends StatelessWidget {
  const _SunEndpoint({
    required this.icon,
    required this.label,
    required this.time,
    required this.color,
    required this.crossAxisAlignment,
  });

  final IconData icon;
  final String label;
  final String time;
  final Color color;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 3),
        Text(time, style: theme.textTheme.titleMedium?.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _SunArcPainter extends CustomPainter {
  _SunArcPainter({
    required this.progress,
    required this.isDaylight,
    required this.trackColor,
  });

  final double progress;
  final bool isDaylight;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height - 8;
    final horizontalInset = 18.0;
    final arcWidth = size.width - horizontalInset * 2;
    final arcHeight = size.height - 20;
    final rect = Rect.fromLTWH(
      horizontalInset,
      horizonY - arcHeight,
      arcWidth,
      arcHeight * 2,
    );

    // Horizon line
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      Paint()
        ..color = trackColor
        ..strokeWidth = 1.2,
    );

    // Dashed remaining track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    // Elapsed golden path
    if (progress > 0) {
      final elapsedPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFD166), Color(0xFFFF9E7D)],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, math.pi, math.pi * progress, false, elapsedPaint);
    }

    // Current sun dot position along the upper semicircle
    final angle = math.pi + (math.pi * progress);
    final sunCenter = Offset(
      rect.center.dx + (rect.width / 2) * math.cos(angle),
      rect.center.dy + (rect.height / 2) * math.sin(angle),
    );

    if (isDaylight) {
      canvas.drawCircle(
        sunCenter,
        13,
        Paint()
          ..color = const Color(0xFFFFC857).withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(sunCenter, 7, Paint()..color = const Color(0xFFFFD54F));
    } else {
      canvas.drawCircle(
        sunCenter,
        5.5,
        Paint()..color = const Color(0xFF90CAF9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDaylight != isDaylight ||
        oldDelegate.trackColor != trackColor;
  }
}
