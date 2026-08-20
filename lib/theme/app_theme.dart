// 4 套主题 —— warm / minimal / colorful / dark
// 对应原 colors_and_type.css

import 'package:flutter/material.dart';

import '../models/enums.dart';
import 'tokens.dart';

class AppThemes {
  static final Map<ThemeName, ThemeTokens> tokens = {
    ThemeName.warm: const ThemeTokens(
      name: 'warm',
      primary: Color(0xFFE8734A),
      primaryForeground: Color(0xFFFFFFFF),
      primary50: Color(0xFFFFF0EB),
      background: Color(0xFFFFF8F5),
      foreground: Color(0xFF2D1F1C),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF2D1F1C),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF2D1F1C),
      muted: Color(0xFFF5EDE9),
      mutedForeground: Color(0xFF8B7D7A),
      border: Color(0xFFF0E8E5),
      input: Color(0xFFF5EDE9),
      ring: Color(0xFFE8734A),
      success: Color(0xFF4CAF84),
      warning: Color(0xFFF0A050),
      error: Color(0xFFE05555),
      info: Color(0xFF5B9BD5),
      isDark: false,
      heroGradient: [Color(0xFFFFE0D6), Color(0xFFFFF0EB)],
      heroOverlay: Color(0x99FFFFFF),
      shadowLow: Color(0x10000000),
      primaryFocusRing: Color(0x33E8734A),
    ),
    ThemeName.minimal: const ThemeTokens(
      name: 'minimal',
      primary: Color(0xFF4D9B8C),
      primaryForeground: Color(0xFFFFFFFF),
      primary50: Color(0xFFE6F4F0),
      background: Color(0xFFF6FAF9),
      foreground: Color(0xFF1F2D2A),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF1F2D2A),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF1F2D2A),
      muted: Color(0xFFEDF3F1),
      mutedForeground: Color(0xFF7A8D89),
      border: Color(0xFFE3EBE9),
      input: Color(0xFFEDF3F1),
      ring: Color(0xFF4D9B8C),
      success: Color(0xFF4CAF84),
      warning: Color(0xFFF0A050),
      error: Color(0xFFE05555),
      info: Color(0xFF5B9BD5),
      isDark: false,
      heroGradient: [Color(0xFFD7EBE5), Color(0xFFE6F4F0)],
      heroOverlay: Color(0x99FFFFFF),
      shadowLow: Color(0x10000000),
      primaryFocusRing: Color(0x334D9B8C),
    ),
    ThemeName.colorful: const ThemeTokens(
      name: 'colorful',
      primary: Color(0xFFFF6B6B),
      primaryForeground: Color(0xFFFFFFFF),
      primary50: Color(0xFFFFEAEA),
      background: Color(0xFFFFFAFF),
      foreground: Color(0xFF2A1F2D),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF2A1F2D),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF2A1F2D),
      muted: Color(0xFFF5EDF5),
      mutedForeground: Color(0xFF8D7A8B),
      border: Color(0xFFE8E0E8),
      input: Color(0xFFF5EDF5),
      ring: Color(0xFFFF6B6B),
      success: Color(0xFF4CAF84),
      warning: Color(0xFFF0A050),
      error: Color(0xFFE05555),
      info: Color(0xFF5B9BD5),
      isDark: false,
      heroGradient: [Color(0xFFFFD7E0), Color(0xFFFFEAEA)],
      heroOverlay: Color(0x99FFFFFF),
      shadowLow: Color(0x10000000),
      primaryFocusRing: Color(0x33FF6B6B),
    ),
    ThemeName.dark: const ThemeTokens(
      name: 'dark',
      primary: Color(0xFFD4A853),
      primaryForeground: Color(0xFF1A1412),
      primary50: Color(0xFF2A1410),
      background: Color(0xFF1A1412),
      foreground: Color(0xFFF0E8E5),
      card: Color(0xFF241C1A),
      cardForeground: Color(0xFFF0E8E5),
      popover: Color(0xFF2A201E),
      popoverForeground: Color(0xFFF0E8E5),
      muted: Color(0xFF2A201E),
      mutedForeground: Color(0xFF9B8D8A),
      border: Color(0xFF3A2E2B),
      input: Color(0xFF2A201E),
      ring: Color(0xFFD4A853),
      success: Color(0xFF4CAF84),
      warning: Color(0xFFF0A050),
      error: Color(0xFFE05555),
      info: Color(0xFF5B9BD5),
      isDark: true,
      heroGradient: [Color(0xFF2A1410), Color(0xFF3A1A14)],
      heroOverlay: Color(0x33000000),
      shadowLow: Color(0x40000000),
      primaryFocusRing: Color(0x33D4A853),
    ),
  };

  static ThemeData themeData(ThemeName name) {
    final t = tokens[name]!;
    final colorScheme = ColorScheme(
      brightness: t.isDark ? Brightness.dark : Brightness.light,
      primary: t.primary,
      onPrimary: t.primaryForeground,
      secondary: t.primary,
      onSecondary: t.primaryForeground,
      error: t.error,
      onError: Colors.white,
      surface: t.card,
      onSurface: t.cardForeground,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: t.isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: t.background,
      cardColor: t.card,
      dividerColor: t.border,
      primaryColor: t.primary,
      iconTheme: IconThemeData(color: t.foreground),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.foreground,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: _buildTextTheme(t),
      cardTheme: CardTheme(
        color: t.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
          side: BorderSide(color: t.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.input,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
          borderSide: BorderSide(color: t.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
          borderSide: BorderSide(color: t.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
          borderSide: BorderSide(color: t.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.primaryForeground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: t.primary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return t.primaryForeground;
          return t.mutedForeground;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return t.primary;
          return t.muted;
        }),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: t.popover,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: t.card,
        selectedItemColor: t.primary,
        unselectedItemColor: t.mutedForeground,
        type: BottomNavigationBarType.fixed,
      ),
      extensions: <ThemeExtension<dynamic>>[
        AppColorTokens.fromTheme(t),
      ],
    );
  }

  static TextTheme _buildTextTheme(ThemeTokens t) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        color: t.foreground,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: t.foreground,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: t.foreground,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: t.foreground,
      ),
      bodyLarge: TextStyle(fontSize: 15, color: t.foreground),
      bodyMedium: TextStyle(fontSize: 15, color: t.foreground),
      bodySmall: TextStyle(fontSize: 13, color: t.mutedForeground),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: t.foreground,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: t.mutedForeground,
      ),
    );
  }
}

/// 通过 ThemeExtension 暴露自定义 token 给 Widget 直接访问
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.primary50,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.input,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.heroGradient,
    required this.heroOverlay,
    required this.shadowLow,
    required this.primaryFocusRing,
  });

  final Color primary50;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color input;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final List<Color> heroGradient;
  final Color heroOverlay;
  final Color shadowLow;
  final Color primaryFocusRing;

  factory AppColorTokens.fromTheme(ThemeTokens t) => AppColorTokens(
        primary50: t.primary50,
        muted: t.muted,
        mutedForeground: t.mutedForeground,
        border: t.border,
        input: t.input,
        success: t.success,
        warning: t.warning,
        error: t.error,
        info: t.info,
        heroGradient: t.heroGradient,
        heroOverlay: t.heroOverlay,
        shadowLow: t.shadowLow,
        primaryFocusRing: t.primaryFocusRing,
      );

  @override
  AppColorTokens copyWith({
    Color? primary50,
    Color? muted,
    Color? mutedForeground,
    Color? border,
    Color? input,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    List<Color>? heroGradient,
    Color? heroOverlay,
    Color? shadowLow,
    Color? primaryFocusRing,
  }) =>
      AppColorTokens(
        primary50: primary50 ?? this.primary50,
        muted: muted ?? this.muted,
        mutedForeground: mutedForeground ?? this.mutedForeground,
        border: border ?? this.border,
        input: input ?? this.input,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        error: error ?? this.error,
        info: info ?? this.info,
        heroGradient: heroGradient ?? this.heroGradient,
        heroOverlay: heroOverlay ?? this.heroOverlay,
        shadowLow: shadowLow ?? this.shadowLow,
        primaryFocusRing: primaryFocusRing ?? this.primaryFocusRing,
      );

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      primary50: Color.lerp(primary50, other.primary50, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      input: Color.lerp(input, other.input, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      heroGradient: _lerpColorList(heroGradient, other.heroGradient, t),
      heroOverlay: Color.lerp(heroOverlay, other.heroOverlay, t)!,
      shadowLow: Color.lerp(shadowLow, other.shadowLow, t)!,
      primaryFocusRing:
          Color.lerp(primaryFocusRing, other.primaryFocusRing, t)!,
    );
  }

  static List<Color> _lerpColorList(List<Color> a, List<Color> b, double t) {
    if (a.length != b.length) return t < 0.5 ? a : b;
    return [
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ];
  }
}

extension AppColorsContext on BuildContext {
  AppColorTokens get colors => Theme.of(this).extension<AppColorTokens>()!;
}
