import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../models/location_model.dart';

/// Top header displaying SkyCast branding, active city & country, and quick actions.
class LocationHeader extends StatelessWidget {
  const LocationHeader({
    super.key,
    required this.location,
    required this.onSearchTap,
    required this.onLocateTap,
    required this.onSettingsTap,
    this.onToggleTheme,
    this.isDarkMode = false,
    this.localDateTime,
    this.isLocating = false,
  });

  final WeatherLocation? location;
  final DateTime? localDateTime;
  final bool isLocating;
  final bool isDarkMode;
  final VoidCallback onSearchTap;
  final VoidCallback onLocateTap;
  final VoidCallback onSettingsTap;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subtle SkyCast branding row with action icon buttons.
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.cloud_done_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 9),
            Text(
              AppConstants.appName,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 14,
                letterSpacing: 0.4,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
              ),
            ),
            const Spacer(),
            _HeaderIconButton(
              icon: isLocating ? null : Icons.my_location_rounded,
              tooltip: 'Use current GPS location',
              onTap: isLocating ? null : onLocateTap,
              child: isLocating
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            _HeaderIconButton(
              icon: Icons.search_rounded,
              tooltip: 'Search city',
              onTap: onSearchTap,
            ),
            if (onToggleTheme != null) ...[
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_outlined,
                tooltip: isDarkMode
                    ? 'Switch to Light Mode'
                    : 'Switch to Dark Mode',
                onTap: onToggleTheme,
              ),
            ],
            const SizedBox(width: 8),
            _HeaderIconButton(
              icon: Icons.tune_rounded,
              tooltip: 'Settings',
              onTap: onSettingsTap,
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Tappable city & country header that opens search directly.
        InkWell(
          onTap: onSearchTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                if (location?.isCurrentLocation == true) ...[
                  Icon(
                    Icons.near_me_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                ] else ...[
                  Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    location?.name ?? 'Select Location',
                    style: theme.textTheme.headlineMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 22,
                  color: colors.subtleText,
                ),
              ],
            ),
          ),
        ),
        if (location != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              [
                if (location!.subtitle.isNotEmpty) location!.subtitle,
                if (localDateTime != null)
                  DateFormatter.formatHeaderDate(localDateTime!),
              ].join(' • '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.subtleText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.onTap,
    this.icon,
    this.child,
  });

  final IconData? icon;
  final Widget? child;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(color: colors.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child:
                  child ??
                  Icon(
                    icon,
                    size: 19,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
