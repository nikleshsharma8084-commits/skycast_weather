import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const SkyCastApp());
}

/// Root widget for SkyCast Weather wiring Provider state management and themes.
class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key, this.weatherProvider});

  /// Optional injected provider for widget tests.
  final WeatherProvider? weatherProvider;

  @override
  Widget build(BuildContext context) {
    final child = Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final isDark = switch (provider.themeMode) {
          ThemeMode.light => false,
          ThemeMode.dark => true,
          ThemeMode.system =>
            MediaQuery.platformBrightnessOf(context) == Brightness.dark,
        };

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.themeMode,
            home: const HomeScreen(),
          ),
        );
      },
    );

    if (weatherProvider != null) {
      return ChangeNotifierProvider<WeatherProvider>.value(
        value: weatherProvider!,
        child: child,
      );
    }

    return ChangeNotifierProvider<WeatherProvider>(
      create: (_) => WeatherProvider(),
      child: child,
    );
  }
}
