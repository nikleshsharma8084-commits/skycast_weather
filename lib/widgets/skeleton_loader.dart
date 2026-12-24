import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Pulsing skeleton placeholder matching the HomeScreen layout during initial load.
class WeatherSkeletonLoader extends StatefulWidget {
  const WeatherSkeletonLoader({super.key});

  @override
  State<WeatherSkeletonLoader> createState() => _WeatherSkeletonLoaderState();
}

class _WeatherSkeletonLoaderState extends State<WeatherSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !MediaQuery.disableAnimationsOf(context) &&
          !_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final boxColor = Color.lerp(
            colors.shimmerBase,
            colors.shimmerHighlight,
            Curves.easeInOut.transform(_controller.value),
          )!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SkeletonBox(color: boxColor, width: 170, height: 28, radius: 10),
              const SizedBox(height: 8),
              _SkeletonBox(color: boxColor, width: 220, height: 15, radius: 8),
              const SizedBox(height: 22),
              _SkeletonBox(
                color: boxColor,
                width: double.infinity,
                height: 215,
                radius: 30,
              ),
              const SizedBox(height: 18),
              _SkeletonBox(
                color: boxColor,
                width: double.infinity,
                height: 150,
                radius: 24,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SkeletonBox(
                      color: boxColor,
                      width: double.infinity,
                      height: 120,
                      radius: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SkeletonBox(
                      color: boxColor,
                      width: double.infinity,
                      height: 120,
                      radius: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SkeletonBox(
                      color: boxColor,
                      width: double.infinity,
                      height: 120,
                      radius: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SkeletonBox(
                      color: boxColor,
                      width: double.infinity,
                      height: 120,
                      radius: 22,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.color,
    required this.width,
    required this.height,
    required this.radius,
  });

  final Color color;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
