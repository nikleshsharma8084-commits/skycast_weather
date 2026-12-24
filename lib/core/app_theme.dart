import 'package:material_ui/material_ui.dart';

import 'utils/weather_code_mapper.dart';

/// Custom semantic palette extension so every card, border, and gradient
/// stays crisp and readable in both dark and light themes.
@immutable
class SkyCastColors extends ThemeExtension<SkyCastColors> {
  const SkyCastColors({
    required this.cardBackground,
    required this.cardBorder,
    required this.cardElevated,
    required this.subtleText,
    required this.accentGlow,
    required this.chipBackground,
    required this.divider,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.tempCold,
    required this.tempWarm,
    required this.tempHot,
  });

  final Color cardBackground;
  final Color cardBorder;
  final Color cardElevated;
  final Color subtleText;
  final Color accentGlow;
  final Color chipBackground;
  final Color divider;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color tempCold;
  final Color tempWarm;
  final Color tempHot;

  static const SkyCastColors dark = SkyCastColors(
    cardBackground: Color(0xB3101F38),
    cardBorder: Color(0x1FFFFFFF),
    cardElevated: Color(0xCC172B4B),
    subtleText: Color(0xFFA9BDD9),
    accentGlow: Color(0xFF5AB8FF),
    chipBackground: Color(0x265AB8FF),
    divider: Color(0x1AFFFFFF),
    shimmerBase: Color(0xFF13223B),
    shimmerHighlight: Color(0xFF1E355A),
    tempCold: Color(0xFF56CCF2),
    tempWarm: Color(0xFFFFD166),
    tempHot: Color(0xFFFF7A59),
  );

  static const SkyCastColors light = SkyCastColors(
    cardBackground: Color(0xD9FFFFFF),
    cardBorder: Color(0x1A0B2545),
    cardElevated: Color(0xF5FFFFFF),
    subtleText: Color(0xFF4F6482),
    accentGlow: Color(0xFF1D7FE2),
    chipBackground: Color(0x1A1D7FE2),
    divider: Color(0x140B2545),
    shimmerBase: Color(0xFFDCE7F5),
    shimmerHighlight: Color(0xFFEEF5FD),
    tempCold: Color(0xFF2B8ED6),
    tempWarm: Color(0xFFF2A900),
    tempHot: Color(0xFFE85D3F),
  );

  @override
  SkyCastColors copyWith({
    Color? cardBackground,
    Color? cardBorder,
    Color? cardElevated,
    Color? subtleText,
    Color? accentGlow,
    Color? chipBackground,
    Color? divider,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? tempCold,
    Color? tempWarm,
    Color? tempHot,
  }) {
    return SkyCastColors(
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      cardElevated: cardElevated ?? this.cardElevated,
      subtleText: subtleText ?? this.subtleText,
      accentGlow: accentGlow ?? this.accentGlow,
      chipBackground: chipBackground ?? this.chipBackground,
      divider: divider ?? this.divider,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      tempCold: tempCold ?? this.tempCold,
      tempWarm: tempWarm ?? this.tempWarm,
      tempHot: tempHot ?? this.tempHot,
    );
  }

  @override
  SkyCastColors lerp(covariant ThemeExtension<SkyCastColors>? other, double t) {
    if (other is! SkyCastColors) return this;
    return SkyCastColors(
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      subtleText: Color.lerp(subtleText, other.subtleText, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(
        shimmerHighlight,
        other.shimmerHighlight,
        t,
      )!,
      tempCold: Color.lerp(tempCold, other.tempCold, t)!,
      tempWarm: Color.lerp(tempWarm, other.tempWarm, t)!,
      tempHot: Color.lerp(tempHot, other.tempHot, t)!,
    );
  }
}

/// Convenience getter for SkyCast semantic colors from any BuildContext.
extension SkyCastThemeX on BuildContext {
  SkyCastColors get skyColors =>
      Theme.of(this).extension<SkyCastColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? SkyCastColors.dark
          : SkyCastColors.light);

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

/// Centralized theme definitions and dynamic weather backdrop gradients.
class AppTheme {
  AppTheme._();

  // Signature SkyCast dark palette
  static const Color background = Color(0xFF070F1F);
  static const Color surface = Color(0xFF101F38);
  static const Color primary = Color(0xFF5AB8FF);
  static const Color secondary = Color(0xFF7AD7F0);
  static const Color textPrimary = Color(0xFFF4F8FF);
  static const Color textSecondary = Color(0xFFA9BDD9);

  // Clean atmospheric light palette
  static const Color lightBackground = Color(0xFFEAF3FD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF1776D1);
  static const Color lightTextPrimary = Color(0xFF0D213A);
  static const Color lightTextSecondary = Color(0xFF4F6482);

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Color(0xFF041C32),
      secondary: secondary,
      onSecondary: Color(0xFF06202B),
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: Color(0xFF192E50),
      error: Color(0xFFFF7B7B),
      onError: Color(0xFF2B0A0A),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      extensions: const [SkyCastColors.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: SkyCastColors.dark.cardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 78,
          fontWeight: FontWeight.w200,
          letterSpacing: -3,
          height: 0.95,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: textSecondary),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
          color: textPrimary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
          color: textSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF132441),
        hintStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: primary, width: 1.4),
        ),
      ),
      dividerColor: SkyCastColors.dark.divider,
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: lightPrimary,
      onPrimary: Colors.white,
      secondary: Color(0xFF2AA7C9),
      onSecondary: Colors.white,
      surface: lightSurface,
      onSurface: lightTextPrimary,
      surfaceContainerHighest: Color(0xFFE0ECF9),
      error: Color(0xFFD64545),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: colorScheme,
      extensions: const [SkyCastColors.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: lightTextPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: SkyCastColors.light.cardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x1A0B2545)),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 78,
          fontWeight: FontWeight.w200,
          letterSpacing: -3,
          height: 0.95,
          color: lightTextPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: lightTextPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: lightTextPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: lightTextPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: lightTextSecondary),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
          color: lightTextPrimary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
          color: lightTextSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: lightTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0x1A0B2545)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0x1A0B2545)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: lightPrimary, width: 1.4),
        ),
      ),
      dividerColor: SkyCastColors.light.divider,
    );
  }

  /// Returns an atmospheric background gradient tuned to brightness and weather condition.
  static LinearGradient backgroundGradient({
    required bool isDark,
    WeatherVisualType? visualType,
  }) {
    if (isDark) {
      final colors = switch (visualType) {
        WeatherVisualType.clearDay => const [
          Color(0xFF0A2247),
          Color(0xFF0E2C58),
          Color(0xFF071122),
        ],
        WeatherVisualType.clearNight => const [
          Color(0xFF050B18),
          Color(0xFF0C1A36),
          Color(0xFF102447),
        ],
        WeatherVisualType.rain ||
        WeatherVisualType.heavyRain ||
        WeatherVisualType.drizzle => const [
          Color(0xFF071220),
          Color(0xFF0D2036),
          Color(0xFF0B1829),
        ],
        WeatherVisualType.thunderstorm => const [
          Color(0xFF090E1C),
          Color(0xFF161E38),
          Color(0xFF0B1325),
        ],
        WeatherVisualType.snow => const [
          Color(0xFF0E1D34),
          Color(0xFF172D4D),
          Color(0xFF0A1426),
        ],
        WeatherVisualType.fog || WeatherVisualType.cloudy => const [
          Color(0xFF0C1728),
          Color(0xFF15253B),
          Color(0xFF0A1220),
        ],
        _ => const [Color(0xFF061022), Color(0xFF0C1F3E), Color(0xFF081427)],
      };
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      );
    }

    final colors = switch (visualType) {
      WeatherVisualType.clearDay => const [
        Color(0xFFCDE6FF),
        Color(0xFFE7F3FF),
        Color(0xFFF6FAFF),
      ],
      WeatherVisualType.rain ||
      WeatherVisualType.heavyRain ||
      WeatherVisualType.drizzle => const [
        Color(0xFFCFDFEE),
        Color(0xFFE2EDF7),
        Color(0xFFF2F6FA),
      ],
      WeatherVisualType.thunderstorm => const [
        Color(0xFFC8D4E6),
        Color(0xFFDDE5F2),
        Color(0xFFEEF2F8),
      ],
      WeatherVisualType.snow => const [
        Color(0xFFDCEBF8),
        Color(0xFFEDF5FC),
        Color(0xFFF8FBFF),
      ],
      _ => const [Color(0xFFD6E9FC), Color(0xFFEAF3FD), Color(0xFFF7FAFF)],
    };
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
    );
  }
}
