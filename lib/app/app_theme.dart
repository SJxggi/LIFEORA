import 'package:flutter/material.dart';

/// Centralized LIFEORA theme definitions.
///
/// This file is introduced in Stage 2. The existing app remains unchanged
/// until the next step wires these themes into LifeoraApp.
class LifeoraTheme {
  LifeoraTheme._();

  static const Color seedColor = Color(0xFF668C7A);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE8ECE7)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F5),
          surfaceTintColor: Colors.transparent,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
          surface: const Color(0xFF151A18),
        ),
        scaffoldBackgroundColor: const Color(0xFF101412),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFF1B231F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF2B3931)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101412),
          surfaceTintColor: Colors.transparent,
        ),
      );
}
