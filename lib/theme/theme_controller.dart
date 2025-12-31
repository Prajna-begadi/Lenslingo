import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  bool isDark = true;

  void toggleTheme() {
    isDark = !isDark;
    notifyListeners();
  }

  ThemeData get theme => isDark ? darkTheme : lightTheme;

  // -----------------------------------------------------------
  // 💜 DEEP SOFT RUSH — DARK THEME (DO NOT TOUCH)
  // -----------------------------------------------------------
  ThemeData get darkTheme {
    const Color bgDark = Color(0xFF11071F);
    const Color surfaceDark = Color(0xFF1A0E2B);
    const Color primarySoft = Color(0xFF7442C8);
    const Color secondarySoft = Color(0xFFA076F1);

    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: primarySoft,
        secondary: secondarySoft,
        surface: surfaceDark,
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardColor: surfaceDark,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Color(0xFFC9B7E9)),
        titleLarge: TextStyle(color: Colors.white),
        headlineSmall: TextStyle(color: Colors.white),
      ),
    );
  }

  // -----------------------------------------------------------
  // ☀️ LIGHT THEME — FIXED TEXT VISIBILITY
  // -----------------------------------------------------------
  ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(
        primary: Colors.deepPurple,
        secondary: Colors.pinkAccent,
        surface: Colors.white,
        onSurface: Colors.black,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Colors.black87),
        titleLarge: TextStyle(color: Colors.black),
        headlineSmall: TextStyle(color: Colors.black),
      ),
    );
  }
}
