import 'package:flutter/material.dart';

class ToolHandoffTheme {
  const ToolHandoffTheme._();

  static ThemeData build() {
    return ThemeData(
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF405B8A),
        primary: const Color(0xFF405B8A),
        secondary: const Color(0xFFBF7D47),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F6F9),
      useMaterial3: true,
    );
  }
}
