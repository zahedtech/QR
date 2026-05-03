import 'package:flutter/material.dart';

/// Muted, low-saturation dark theme (FR-005): primary actions stay readable but not neon.
class AppTheme {
  AppTheme._();

  static const Color _surface = Color(0xFF121412);
  static const Color _surfaceLow = Color(0xFF181B19);
  static const Color _surfaceHigh = Color(0xFF222624);
  static const Color _mutedPrimary = Color(0xFF8B9C92);
  static const Color _mutedPrimaryDim = Color(0xFF6A7A72);
  static const Color _onMuted = Color(0xFF0E1210);
  static const Color _outline = Color(0xFF5C6560);
  static const Color _textSecondary = Color(0xFFB0B5B2);
  static const Color _accentSubdued = Color(0xFF7D8F84);

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: _mutedPrimary,
      onPrimary: _onMuted,
      secondary: _accentSubdued,
      onSecondary: _onMuted,
      surface: _surface,
      onSurface: const Color(0xFFE8EAE9),
      onSurfaceVariant: _textSecondary,
      outline: _outline,
      surfaceContainerHighest: _surfaceHigh,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _surface,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: _surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _surfaceLow,
        indicatorColor: _mutedPrimary.withValues(alpha: 0.28),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? _mutedPrimary
                : _textSecondary,
            fontSize: 12,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? _mutedPrimary
                : _textSecondary,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _mutedPrimary,
          foregroundColor: _onMuted,
          disabledBackgroundColor: _mutedPrimaryDim.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _surfaceHigh,
          foregroundColor: scheme.onSurface,
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _mutedPrimaryDim),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: _surfaceHigh,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _mutedPrimary.withValues(alpha: 0.7)),
        ),
      ),
    );
  }

  /// Surfaces used by screens that need explicit tokens matching the muted palette.
  static Color get surfaceLow => _surfaceLow;
  static Color get surfaceHigh => _surfaceHigh;
  static Color get mutedPrimary => _mutedPrimary;
  static Color get mutedPrimaryDim => _mutedPrimaryDim;
  static Color get onMuted => _onMuted;
  static Color get textSecondary => _textSecondary;
  static Color get accentSubdued => _accentSubdued;
  static Color get outline => _outline;
}
