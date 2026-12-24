import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/location_model.dart';
import '../providers/weather_provider.dart';
import '../services/location_service.dart';
import '../widgets/air_quality_card.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast.dart';
import '../widgets/hourly_forecast.dart';
import '../widgets/location_header.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sun_path_card.dart';
import '../widgets/weather_alert_banner.dart';
import '../widgets/weather_details.dart';
import 'forecast_screen.dart' deferred as forecast_screen;
import 'search_screen.dart' deferred as search_screen;
import 'settings_screen.dart' deferred as settings_screen;

/// Main atmospheric weather dashboard for SkyCast Weather.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Kick off preference & weather initialization after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WeatherProvider>().initialize();
      }
    });
  }

  Future<void> _openSearch() async {
    await search_screen.loadLibrary();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => search_screen.SearchScreen()),
    );
  }

  Future<void> _openForecast() async {
    await forecast_screen.loadLibrary();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => forecast_screen.ForecastScreen()),
    );
  }

  Future<void> _openSettings() async {
    await settings_screen.loadLibrary();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => settings_screen.SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final weather = provider.weather;
    final visualType = weather != null
        ? WeatherCodeMapper.map(
            weather.weatherCode,
            isDay: weather.isDay,
          ).visualType
        : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient(
          isDark: context.isDarkMode,
          visualType: visualType,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: provider.refresh,
            color: Theme.of(context).colorScheme.primary,
            backgroundColor: context.skyColors.cardElevated,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  children: [
                    LocationHeader(
                      location: weather?.location ?? provider.selectedLocation,
                      localDateTime: weather?.currentTime,
                      isLocating: provider.isLocating,
                      isDarkMode: context.isDarkMode,
                      onSearchTap: _openSearch,
                      onLocateTap: provider.loadCurrentLocationWeather,
                      onToggleTheme: provider.toggleTheme,
                      onSettingsTap: _openSettings,
                    ),
                    const SizedBox(height: 18),
                    if (provider.errorMessage != null && weather != null) ...[
                      _InlineErrorBanner(
                        message: provider.errorMessage!,
                        onDismissOrRetry: provider.refresh,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (provider.isRefreshing) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: context.skyColors.divider,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutCubic,
                      child: _buildBody(context, provider),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    final weather = provider.weather;

    if ((provider.status == WeatherStatus.initial ||
            provider.status == WeatherStatus.loading) &&
        weather == null) {
      return const WeatherSkeletonLoader(key: ValueKey('loading'));
    }

    if (provider.status == WeatherStatus.error && weather == null) {
      return _ErrorStateView(
        key: const ValueKey('error'),
        message: provider.errorMessage ?? 'Unable to load weather data.',
        failureType: provider.locationFailureType,
        onRetry: provider.refresh,
        onSearchTap: _openSearch,
        onOpenAppSettings: provider.openAppSettings,
        onOpenLocationSettings: provider.openLocationSettings,
        onQuickCityTap: (city) => provider.selectLocation(city),
      );
    }

    if (weather == null) {
      return _ErrorStateView(
        key: const ValueKey('empty'),
        message: 'Search for a city or enable GPS to view live weather.',
        failureType: null,
        onRetry: provider.loadCurrentLocationWeather,
        onSearchTap: _openSearch,
        onOpenAppSettings: provider.openAppSettings,
        onOpenLocationSettings: provider.openLocationSettings,
        onQuickCityTap: (city) => provider.selectLocation(city),
      );
    }

    final advisories = weather.advisories;

    return Column(
      key: ValueKey(
        'weather-${weather.location.latitude}-${weather.location.longitude}',
      ),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FadeSlideIn(
          delayMs: 0,
          child: CurrentWeatherCard(
            weather: weather,
            temperatureUnit: provider.temperatureUnit,
          ),
        ),
        if (advisories.isNotEmpty) ...[
          const SizedBox(height: 16),
          _FadeSlideIn(
            delayMs: 60,
            child: WeatherAlertBanner(advisories: advisories),
          ),
        ],
        const SizedBox(height: 18),
        _FadeSlideIn(
          delayMs: 110,
          child: HourlyForecastCard(
            hourly: weather.hourly,
            temperatureUnit: provider.temperatureUnit,
            onSeeAllTap: _openForecast,
          ),
        ),
        const SizedBox(height: 18),
        _FadeSlideIn(
          delayMs: 160,
          child: DailyForecastCard(
            daily: weather.daily,
            temperatureUnit: provider.temperatureUnit,
            onOpenForecastScreen: _openForecast,
          ),
        ),
        const SizedBox(height: 20),
        _FadeSlideIn(
          delayMs: 210,
          child: WeatherDetailsGrid(
            weather: weather,
            windUnit: provider.windUnit,
            pressureUnit: provider.pressureUnit,
            temperatureUnit: provider.temperatureUnit,
          ),
        ),
        if (weather.sunrise != null && weather.sunset != null) ...[
          const SizedBox(height: 18),
          _FadeSlideIn(
            delayMs: 250,
            child: SunPathCard(
              sunrise: weather.sunrise!,
              sunset: weather.sunset!,
              localTime: weather.currentTime,
            ),
          ),
        ],
        if (weather.airQuality != null) ...[
          const SizedBox(height: 18),
          _FadeSlideIn(
            delayMs: 290,
            child: AirQualityCard(airQuality: weather.airQuality!),
          ),
        ],
        const SizedBox(height: 22),
        Center(
          child: Text(
            'Live weather data by Open-Meteo',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.skyColors.subtleText.withValues(alpha: 0.75),
            ),
          ),
        ),
      ],
    );
  }
}

class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.delayMs, required this.child});

  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({
    required this.message,
    required this.onDismissOrRetry,
  });

  final String message;
  final VoidCallback onDismissOrRetry;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: errorColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: errorColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: errorColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 12.5),
            ),
          ),
          TextButton(onPressed: onDismissOrRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    super.key,
    required this.message,
    required this.failureType,
    required this.onRetry,
    required this.onSearchTap,
    required this.onOpenAppSettings,
    required this.onOpenLocationSettings,
    required this.onQuickCityTap,
  });

  final String message;
  final LocationFailureType? failureType;
  final VoidCallback onRetry;
  final VoidCallback onSearchTap;
  final Future<bool> Function() onOpenAppSettings;
  final Future<bool> Function() onOpenLocationSettings;
  final ValueChanged<WeatherLocation> onQuickCityTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.skyColors;

    final icon = switch (failureType) {
      LocationFailureType.serviceDisabled => Icons.location_off_rounded,
      LocationFailureType.permissionDenied ||
      LocationFailureType.permissionDeniedForever =>
        Icons.wrong_location_rounded,
      _ => Icons.cloud_off_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 18),
          Text(
            failureType != null
                ? 'Location Access Needed'
                : 'Forecast Unavailable',
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onSearchTap,
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Search City'),
              ),
              if (failureType == LocationFailureType.permissionDeniedForever)
                OutlinedButton.icon(
                  onPressed: onOpenAppSettings,
                  icon: const Icon(Icons.settings_rounded, size: 18),
                  label: const Text('App Settings'),
                )
              else if (failureType == LocationFailureType.serviceDisabled)
                OutlinedButton.icon(
                  onPressed: onOpenLocationSettings,
                  icon: const Icon(Icons.gps_fixed_rounded, size: 18),
                  label: const Text('Enable GPS'),
                )
              else
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try Again'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Divider(color: colors.divider),
          const SizedBox(height: 14),
          Text(
            'Or load live weather for a popular city',
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final city in AppConstants.quickCities.take(4))
                ActionChip(
                  label: Text(city['name'] as String),
                  onPressed: () {
                    onQuickCityTap(
                      WeatherLocation(
                        name: city['name'] as String,
                        country: city['country'] as String,
                        region: city['admin1'] as String?,
                        latitude: (city['latitude'] as num).toDouble(),
                        longitude: (city['longitude'] as num).toDouble(),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
