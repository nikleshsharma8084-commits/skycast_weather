import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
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
        // Never follow OS/browser dark mode automatically; Light Mode is the default
        // unless the user explicitly selects and saves Dark Mode.
        final isDark = provider.themeMode == ThemeMode.dark;
        final effectiveThemeMode = isDark ? ThemeMode.dark : ThemeMode.light;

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
            themeMode: effectiveThemeMode,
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
