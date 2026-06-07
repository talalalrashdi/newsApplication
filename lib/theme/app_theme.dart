import 'package:flutter/material.dart';

class AppTheme {
  static const String _fontFamily = 'IBMPlexSansArabic';
  static const Color _background = Color(0xFFF8F7F3);
  static const Color _surface = Colors.white;
  static const Color _primary = Color(0xFF0E5A6D);
  static const Color _secondary = Color(0xFFE07A5F);
  static const Color _outline = Color(0xFFD8CFC1);

  static ThemeData get lightTheme {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: _primary,
      secondary: _secondary,
      surface: _surface,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: _fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _background,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF1D1B16),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: _surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        side: const BorderSide(color: _outline),
        backgroundColor: Colors.white,
        selectedColor: _primary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF1D1B16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _surface,
        indicatorColor: const Color(0xFFD9F4EE),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle?>(
          (Set<MaterialState> states) {
            final bool isSelected = states.contains(MaterialState.selected);
            return TextStyle(
              color: isSelected ? _primary : const Color(0xFF70685B),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            );
          },
        ),
      ),
      dividerColor: _outline,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1D1B16),
          height: 1.08,
        ),
        headlineSmall: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1D1B16),
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1D1B16),
          height: 1.3,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1D1B16),
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.7,
          color: Color(0xFF342F28),
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          height: 1.65,
          color: Color(0xFF5E5548),
        ),
      ),
    );
  }
}
