import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/unit_converter.dart';
import '../providers/weather_provider.dart';

/// User preferences for appearance, measurement units, and saved locations.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final colors = context.skyColors;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient(isDark: context.isDarkMode),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Settings')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  _SettingsSection(
                    title: 'Appearance',
                    children: [
                      Text(
                        'Theme Mode',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded, size: 17),
                              label: Text('Dark'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded, size: 17),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(
                                Icons.brightness_auto_rounded,
                                size: 17,
                              ),
                              label: Text('Auto'),
                            ),
                          ],
                          selected: {provider.themeMode},
                          onSelectionChanged: (selection) =>
                              provider.setThemeMode(selection.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'Units',
                    children: [
                      _UnitRow<TemperatureUnit>(
                        label: 'Temperature',
                        value: provider.temperatureUnit,
                        segments: const [
                          ButtonSegment(
                            value: TemperatureUnit.celsius,
                            label: Text('°C'),
                          ),
                          ButtonSegment(
                            value: TemperatureUnit.fahrenheit,
                            label: Text('°F'),
                          ),
                        ],
                        onChanged: provider.setTemperatureUnit,
                      ),
                      Divider(height: 26, color: colors.divider),
                      _UnitRow<WindSpeedUnit>(
                        label: 'Wind Speed',
                        value: provider.windUnit,
                        segments: const [
                          ButtonSegment(
                            value: WindSpeedUnit.kmh,
                            label: Text('km/h'),
                          ),
                          ButtonSegment(
                            value: WindSpeedUnit.mph,
                            label: Text('mph'),
                          ),
                          ButtonSegment(
                            value: WindSpeedUnit.ms,
                            label: Text('m/s'),
                          ),
                        ],
                        onChanged: provider.setWindUnit,
                      ),
                      Divider(height: 26, color: colors.divider),
                      _UnitRow<PressureUnit>(
                        label: 'Pressure',
                        value: provider.pressureUnit,
                        segments: const [
                          ButtonSegment(
                            value: PressureUnit.hpa,
                            label: Text('hPa'),
                          ),
                          ButtonSegment(
                            value: PressureUnit.inHg,
                            label: Text('inHg'),
                          ),
                        ],
                        onChanged: provider.setPressureUnit,
                      ),
                    ],
                  ),
                  if (provider.recentLocations.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SettingsSection(
                      title: 'Recent Cities',
                      children: [
                        for (
                          var i = 0;
                          i < provider.recentLocations.length;
                          i++
                        ) ...[
                          Builder(
                            builder: (context) {
                              final city = provider.recentLocations[i];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.location_on_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                                title: Text(city.name),
                                subtitle: city.subtitle.isNotEmpty
                                    ? Text(
                                        city.subtitle,
                                        style: TextStyle(
                                          color: colors.subtleText,
                                          fontSize: 12.5,
                                        ),
                                      )
                                    : null,
                                trailing: IconButton(
                                  tooltip: 'Remove city',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colors.subtleText,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      provider.removeRecentLocation(city),
                                ),
                                onTap: () {
                                  provider.selectLocation(city);
                                  Navigator.of(context).pop();
                                },
                              );
                            },
                          ),
                          if (i < provider.recentLocations.length - 1)
                            Divider(height: 1, color: colors.divider),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'About',
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.cloud_done_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppConstants.appName,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Version ${AppConstants.appVersion}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Weather forecasts, geocoding, and air quality data are '
                        'powered by Open-Meteo (free open-source weather APIs).',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.skyColors;
    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(letterSpacing: 0.9, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _UnitRow<T> extends StatelessWidget {
  const _UnitRow({
    required this.label,
    required this.value,
    required this.segments,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<ButtonSegment<T>> segments;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            segments: segments,
            selected: {value},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ),
      ],
    );
  }
}
