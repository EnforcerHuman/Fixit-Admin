/// The admin app on the Fixit design language.
///
/// The same brand ramp, radius and spacing the customer app uses, declared in
/// one place so a screen reads a token instead of a hex value. Only the tokens
/// this app needs are here; adding one is an edit in this file.
library;

import 'package:flutter/material.dart';

class AdminColors {
  AdminColors._();

  static const Color brandDeep = Color(0xFF03213B);
  static const Color brandInk = Color(0xFF062C4A);
  static const Color brand = Color(0xFF045EA7);
  static const Color brand600 = Color(0xFF0A6FC4);
  static const Color brandSoft = Color(0xFFE8F1F9);

  static const Color canvas = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E9F2);
  static const Color textPrimary = Color(0xFF0B1220);
  static const Color textSecondary = Color(0xFF5A6472);
  static const Color textMuted = Color(0xFF98A2B3);
  static const Color danger = Color(0xFFD92D20);

  /// The header gradient: navy into brand blue, the same one the customer app
  /// uses behind its home header.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandInk, brand, brand600],
    stops: [0.0, 0.62, 1.0],
  );
}

class AdminRadius {
  AdminRadius._();

  static const double sm = 10;
  static const double md = 12;
  static const double xl = 20;
}

class AdminSpace {
  AdminSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

ThemeData buildAdminTheme() {
  final ThemeData base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AdminColors.brand,
      primary: AdminColors.brand600,
      surface: AdminColors.surface,
    ),
  );

  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdminRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    scaffoldBackgroundColor: AdminColors.canvas,
    textTheme: base.textTheme.apply(
      bodyColor: AdminColors.textPrimary,
      displayColor: AdminColors.textPrimary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AdminColors.brand600,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AdminColors.brand,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AdminColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminRadius.md),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AdminColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AdminSpace.md,
        vertical: AdminSpace.md,
      ),
      border: border(AdminColors.border, 1),
      enabledBorder: border(AdminColors.border, 1),
      focusedBorder: border(AdminColors.brand600, 2),
      labelStyle: const TextStyle(color: AdminColors.textSecondary),
    ),
  );
}
