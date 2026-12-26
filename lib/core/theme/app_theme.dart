import 'package:flutter/material.dart';

class Palette {
  static const navy = Color(0xFF0F2744),
      green = Color(0xFF087F5B),
      gold = Color(0xFFC69C52),
      background = Color(0xFFF5F7FA);
  static const gap = 16.0, radius = 20.0;
}

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: Palette.green,
    brightness: brightness,
    primary: dark ? const Color(0xFF62D9B1) : Palette.green,
    secondary: Palette.gold,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colors,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF0C1826)
        : Palette.background,
    textTheme: Typography.material2021().black.apply(
      bodyColor: dark ? Colors.white : Palette.navy,
      displayColor: dark ? Colors.white : Palette.navy,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF0C1826) : Palette.background,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? const Color(0xFF15273A) : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Palette.radius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF15273A) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF15273A) : Colors.white,
      indicatorColor: colors.primaryContainer,
    ),
  );
}
