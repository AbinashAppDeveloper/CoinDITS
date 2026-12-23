import 'package:flutter/material.dart';

class AppConfig {
  // Android emulator connects to the host computer through 10.0.2.2.
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static const String wsUrl = 'ws://10.0.2.2:3000/ws';
}

class AppTheme {
  static const Color backgroundColor = Color(0xFF0B0E11);
  static const Color cardColor = Color(0xFF181D24);
  static const Color primaryColor = Color(0xFFF0B90B);

  static const Color positiveColor = Color(0xFF0ECB81);
  static const Color negativeColor = Color(0xFFF6465D);

  static const Color textColor = Colors.white;
  static const Color secondaryTextColor = Color(0xFF848E9C);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundColor,
    primaryColor: primaryColor,

    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      surface: cardColor,
      error: negativeColor,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: textColor,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    useMaterial3: true,
  );
}
