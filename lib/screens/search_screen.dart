import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../models/location_model.dart';
import '../providers/weather_provider.dart';

/// Manual city search screen backed by the Open-Meteo Geocoding API.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WeatherProvider>().clearSearch();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        context.read<WeatherProvider>().searchCities(value);
      }
    });
  }

  Future<void> _selectCity(WeatherLocation location) async {
    final provider = context.read<WeatherProvider>();
    Navigator.of(context).pop();
    await provider.selectLocation(location);
  }

  Future<void> _useCurrentLocation() async {
    final provider = context.read<WeatherProvider>();
    Navigator.of(context).pop();
    await provider.loadCurrentLocationWeather();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final colors = context.skyColors;
    final theme = Theme.of(context);
    final hasQuery = _controller.text.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient(isDark: context.isDarkMode),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Search Location')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      setState(() {});
                      _onQueryChanged(value);
                    },
                    onSubmitted: provider.searchCities,
                    decoration: InputDecoration(
                      hintText: 'Search city (e.g., London, Tokyo, Mumbai)',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: hasQuery
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _controller.clear();
                                provider.clearSearch();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _GpsActionTile(
                    isLocating: provider.isLocating,
                    onTap: _useCurrentLocation,
                  ),
                  const SizedBox(height: 20),
                  if (provider.isSearching) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ] else if (provider.searchError != null) ...[
                    _SearchMessageCard(
                      icon: Icons.cloud_off_rounded,
                      title: 'Search Failed',
                      message: provider.searchError!,
                    ),
                  ] else if (hasQuery &&
                      _controller.text.trim().length >= 2 &&
                      provider.searchResults.isEmpty) ...[
                    _SearchMessageCard(
                      icon: Icons.search_off_rounded,
                      title: 'No Cities Found',
                      message:
                          'No matches for "${_controller.text.trim()}". Try a different spelling.',
                    ),
                  ] else if (provider.searchResults.isNotEmpty) ...[
                    _SectionLabel(label: 'Search Results'),
                    const SizedBox(height: 8),
                    for (final city in provider.searchResults) ...[
                      _LocationTile(
                        location: city,
                        icon: Icons.location_city_rounded,
                        onTap: () => _selectCity(city),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ] else ...[
                    if (provider.recentLocations.isNotEmpty) ...[
                      _SectionLabel(label: 'Recent Cities'),
                      const SizedBox(height: 8),
                      for (final city in provider.recentLocations) ...[
                        _LocationTile(
                          location: city,
                          icon: Icons.history_rounded,
                          onTap: () => _selectCity(city),
                          trailing: IconButton(
                            tooltip: 'Remove from recent',
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: colors.subtleText,
                            ),
                            onPressed: () =>
                                provider.removeRecentLocation(city),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 14),
                    ],
                    _SectionLabel(label: 'Popular Cities'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in AppConstants.quickCities)
                          ActionChip(
                            avatar: Icon(
                              Icons.public_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            label: Text(item['name'] as String),
                            onPressed: () => _selectCity(
                              WeatherLocation(
                                name: item['name'] as String,
                                country: item['country'] as String,
                                region: item['admin1'] as String?,
                                latitude: (item['latitude'] as num).toDouble(),
                                longitude: (item['longitude'] as num)
                                    .toDouble(),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GpsActionTile extends StatelessWidget {
  const _GpsActionTile({required this.isLocating, required this.onTap});

  final bool isLocating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.skyColors;
    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: InkWell(
        onTap: isLocating ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.my_location_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use Current GPS Location',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Automatically detect your local forecast',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLocating)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.location,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  final WeatherLocation location;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);
    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15.5,
                      ),
                    ),
                    if (location.subtitle.isNotEmpty)
                      Text(
                        location.subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12.8,
                          color: colors.subtleText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: colors.subtleText,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchMessageCard extends StatelessWidget {
  const _SearchMessageCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: colors.subtleText),
          const SizedBox(height: 10),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            message,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(letterSpacing: 0.9, fontWeight: FontWeight.w700),
      ),
    );
  }
}
