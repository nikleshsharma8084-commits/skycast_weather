import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/utils/weather_code_mapper.dart';

/// Animated, custom-painted weather illustration tuned to the current condition.
///
/// Uses lightweight vector painting rather than external raster assets so the
/// icon scales crisply on every screen density and stays dark/light aware.
class WeatherIllustration extends StatefulWidget {
  const WeatherIllustration({
    super.key,
    required this.visualType,
    this.size = 132,
  });

  final WeatherVisualType visualType;
  final double size;

  @override
  State<WeatherIllustration> createState() => _WeatherIllustrationState();
}

class _WeatherIllustrationState extends State<WeatherIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _animationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    // Defer repeating animation until after the first frame paints so initial
    // startup stays snappy on web and low-power devices.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _animationsEnabled && !_controller.isAnimating) {
        _controller.repeat();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _animationsEnabled = !disableAnimations;
    if (disableAnimations && _controller.isAnimating) {
      _controller.stop();
    } else if (!disableAnimations &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
        !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _WeatherIllustrationPainter(
                visualType: widget.visualType,
                progress: _controller.value,
                isDark: Theme.of(context).brightness == Brightness.dark,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WeatherIllustrationPainter extends CustomPainter {
  _WeatherIllustrationPainter({
    required this.visualType,
    required this.progress,
    required this.isDark,
  });

  final WeatherVisualType visualType;
  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final drift = math.sin(progress * 2 * math.pi) * s * 0.025;
    final pulse = 0.5 + 0.5 * math.sin(progress * 2 * math.pi);

    switch (visualType) {
      case WeatherVisualType.clearDay:
        _drawSun(canvas, Offset(s * 0.5, s * 0.5), s * 0.25, pulse);
      case WeatherVisualType.clearNight:
        _drawStars(canvas, s, pulse);
        _drawMoon(canvas, Offset(s * 0.52, s * 0.5), s * 0.24, pulse);
      case WeatherVisualType.partlyCloudyDay:
        _drawSun(canvas, Offset(s * 0.62, s * 0.34), s * 0.17, pulse);
        _drawCloud(
          canvas,
          Offset(s * 0.44 + drift, s * 0.60),
          s * 0.58,
          isDark ? const Color(0xFFE3EFFC) : const Color(0xFFFFFFFF),
          isDark ? const Color(0xFF9FB8D6) : const Color(0xFFBFD3E8),
        );
      case WeatherVisualType.partlyCloudyNight:
        _drawStars(canvas, s, pulse);
        _drawMoon(canvas, Offset(s * 0.66, s * 0.32), s * 0.14, pulse);
        _drawCloud(
          canvas,
          Offset(s * 0.45 + drift, s * 0.60),
          s * 0.58,
          isDark ? const Color(0xFFCBD9EC) : const Color(0xFFF3F7FC),
          isDark ? const Color(0xFF7D93B0) : const Color(0xFFB3C7DE),
        );
      case WeatherVisualType.cloudy:
        _drawCloud(
          canvas,
          Offset(s * 0.58 - drift * 0.7, s * 0.43),
          s * 0.46,
          isDark ? const Color(0xFF9AB0CA) : const Color(0xFFDCE7F3),
          isDark ? const Color(0xFF607693) : const Color(0xFF9FB6CE),
        );
        _drawCloud(
          canvas,
          Offset(s * 0.46 + drift, s * 0.58),
          s * 0.62,
          isDark ? const Color(0xFFD6E4F4) : const Color(0xFFFFFFFF),
          isDark ? const Color(0xFF839AB7) : const Color(0xFFBACCE0),
        );
      case WeatherVisualType.fog:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.5, s * 0.42),
          s * 0.56,
          isDark ? const Color(0xFFBDD0E5) : const Color(0xFFEEF4FA),
          isDark ? const Color(0xFF7389A5) : const Color(0xFFB5C6D9),
        );
        _drawFogLines(canvas, s, drift);
      case WeatherVisualType.drizzle:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.5, s * 0.42),
          s * 0.58,
          isDark ? const Color(0xFFCBDCEF) : const Color(0xFFF4F8FC),
          isDark ? const Color(0xFF758DA9) : const Color(0xFFB0C4DA),
        );
        _drawRain(canvas, s, count: 4, heavy: false);
      case WeatherVisualType.rain:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.5, s * 0.40),
          s * 0.62,
          isDark ? const Color(0xFFB9CDE4) : const Color(0xFFE7EFF8),
          isDark ? const Color(0xFF5D7696) : const Color(0xFF9BB3CD),
        );
        _drawRain(canvas, s, count: 5, heavy: false);
      case WeatherVisualType.heavyRain:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.4, s * 0.39),
          s * 0.64,
          isDark ? const Color(0xFF9FB6D1) : const Color(0xFFD2E0EE),
          isDark ? const Color(0xFF47607E) : const Color(0xFF819BB7),
        );
        _drawRain(canvas, s, count: 7, heavy: true);
      case WeatherVisualType.snow:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.5, s * 0.40),
          s * 0.60,
          isDark ? const Color(0xFFE4EFFA) : const Color(0xFFFFFFFF),
          isDark ? const Color(0xFF8BA3BF) : const Color(0xFFBDD0E4),
        );
        _drawSnow(canvas, s);
      case WeatherVisualType.thunderstorm:
        _drawCloud(
          canvas,
          Offset(s * 0.5 + drift * 0.4, s * 0.38),
          s * 0.64,
          isDark ? const Color(0xFF93A6BE) : const Color(0xFFB8C7DB),
          isDark ? const Color(0xFF3E506B) : const Color(0xFF6B819E),
        );
        _drawRain(canvas, s, count: 4, heavy: true);
        _drawLightning(canvas, s, pulse);
    }
  }

  void _drawSun(Canvas canvas, Offset center, double radius, double pulse) {
    final haloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFFD54F).withValues(alpha: 0.42 + pulse * 0.14),
              const Color(0xFFFFA726).withValues(alpha: 0.14),
              Colors.transparent,
            ],
            stops: const [0.35, 0.7, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: center,
              radius: radius * (2.05 + pulse * 0.18),
            ),
          );
    canvas.drawCircle(center, radius * (2.05 + pulse * 0.18), haloPaint);

    final sunPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE57F), Color(0xFFFFB74D), Color(0xFFFF8F00)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sunPaint);
  }

  void _drawMoon(Canvas canvas, Offset center, double radius, double pulse) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF8CC8FF).withValues(alpha: 0.28 + pulse * 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2.1));
    canvas.drawCircle(center, radius * 2.1, glowPaint);

    final moonPath = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Path()..addOval(
        Rect.fromCircle(
          center: center.translate(radius * 0.42, -radius * 0.24),
          radius: radius * 0.84,
        ),
      ),
    );

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF6FAFF), Color(0xFFC1D9F5)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(moonPath, moonPaint);
  }

  void _drawStars(Canvas canvas, double s, double pulse) {
    final stars = [
      (Offset(s * 0.22, s * 0.24), s * 0.018, 0.0),
      (Offset(s * 0.78, s * 0.20), s * 0.015, 0.35),
      (Offset(s * 0.16, s * 0.56), s * 0.014, 0.65),
      (Offset(s * 0.82, s * 0.52), s * 0.016, 0.2),
      (Offset(s * 0.38, s * 0.15), s * 0.012, 0.8),
    ];
    for (final (offset, r, phase) in stars) {
      final alpha = isDark
          ? (0.4 +
                0.55 * (0.5 + 0.5 * math.sin((progress + phase) * 2 * math.pi)))
          : 0.35;
      final paint = Paint()
        ..color = (isDark ? const Color(0xFFEAF4FF) : const Color(0xFF5A8AC2))
            .withValues(alpha: alpha);
      canvas.drawCircle(offset, r, paint);
    }
  }

  void _drawCloud(
    Canvas canvas,
    Offset center,
    double width,
    Color topColor,
    Color bottomColor,
  ) {
    final h = width * 0.48;
    final left = center.dx - width * 0.5;
    final bottom = center.dy + h * 0.45;

    final path = Path()
      ..moveTo(left + width * 0.22, bottom)
      ..lineTo(left + width * 0.80, bottom)
      ..arcToPoint(
        Offset(left + width * 0.78, bottom - h * 0.56),
        radius: Radius.circular(h * 0.29),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.34, bottom - h * 0.76),
        radius: Radius.circular(h * 0.44),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.22, bottom),
        radius: Radius.circular(h * 0.37),
        clockwise: false,
      )
      ..close();

    final rect = Rect.fromLTWH(left, bottom - h * 1.15, width, h * 1.2);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(rect);

    final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.10);
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();
    canvas.drawPath(path, paint);
  }

  void _drawRain(
    Canvas canvas,
    double s, {
    required int count,
    required bool heavy,
  }) {
    final baseColor = isDark
        ? const Color(0xFF64C5FF)
        : const Color(0xFF2186EB);
    final paint = Paint()
      ..strokeWidth = heavy ? s * 0.028 : s * 0.022
      ..strokeCap = StrokeCap.round;

    final startX = s * 0.26;
    final span = s * 0.48;
    for (var i = 0; i < count; i++) {
      final t = (progress * (heavy ? 2.4 : 1.7) + i * 0.29) % 1.0;
      final x = startX + (span / math.max(1, count - 1)) * i - t * s * 0.04;
      final y = s * 0.62 + t * s * 0.24;
      final len = heavy ? s * 0.12 : s * 0.085;
      paint.color = baseColor.withValues(alpha: (1 - t) * 0.9);
      canvas.drawLine(Offset(x, y), Offset(x - len * 0.28, y + len), paint);
    }
  }

  void _drawSnow(Canvas canvas, double s) {
    final flakeColor = isDark ? Colors.white : const Color(0xFF6DA6E0);
    final paint = Paint();
    const count = 6;
    for (var i = 0; i < count; i++) {
      final t = (progress + i * 0.18) % 1.0;
      final x =
          s * 0.26 +
          (s * 0.48 / (count - 1)) * i +
          math.sin(t * 2 * math.pi + i) * s * 0.025;
      final y = s * 0.61 + t * s * 0.26;
      paint.color = flakeColor.withValues(alpha: (1 - t * 0.85) * 0.95);
      canvas.drawCircle(Offset(x, y), s * (i.isEven ? 0.024 : 0.018), paint);
    }
  }

  void _drawLightning(Canvas canvas, double s, double pulse) {
    final flash = 0.72 + pulse * 0.28;
    final path = Path()
      ..moveTo(s * 0.53, s * 0.55)
      ..lineTo(s * 0.43, s * 0.73)
      ..lineTo(s * 0.52, s * 0.73)
      ..lineTo(s * 0.46, s * 0.91)
      ..lineTo(s * 0.62, s * 0.69)
      ..lineTo(s * 0.53, s * 0.69)
      ..close();

    // Lightweight translucent outer stroke replaces expensive MaskFilter.blur on web.
    final glow = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.28 * flash)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, glow);

    final boltPaint = Paint()
      ..color = const Color(0xFFFFE066).withValues(alpha: flash);
    canvas.drawPath(path, boltPaint);
  }

  void _drawFogLines(Canvas canvas, double s, double drift) {
    final color = isDark ? const Color(0xFF9DB5D0) : const Color(0xFF7B95B0);
    final paint = Paint()
      ..strokeWidth = s * 0.036
      ..strokeCap = StrokeCap.round;

    final rows = [
      (s * 0.22, s * 0.78, s * 0.64, drift * 0.8),
      (s * 0.30, s * 0.82, s * 0.74, -drift),
      (s * 0.20, s * 0.70, s * 0.84, drift * 0.6),
    ];
    for (final (x1, x2, y, dx) in rows) {
      canvas.drawLine(
        Offset(x1 + dx, y),
        Offset(x2 + dx, y),
        paint..color = color.withValues(alpha: 0.72),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherIllustrationPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.visualType != visualType ||
        oldDelegate.isDark != isDark;
  }
}
