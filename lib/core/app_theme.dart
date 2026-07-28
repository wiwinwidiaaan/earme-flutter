import 'package:flutter/material.dart';

/// Design tokens for Earme. Palette: deep teal (trust, calm, "communication")
/// paired with a warm clay/coral accent (energy, human warmth) — chosen to feel
/// distinct from the generic blue-and-white look of the original app.
class AppColors {
  AppColors._();

  static const teal900 = Color(0xFF0E3634);
  static const teal700 = Color(0xFF15534F);
  static const teal500 = Color(0xFF1F7A75);
  static const teal300 = Color(0xFF5FA8A3);
  static const teal100 = Color(0xFFDCEEEC);

  static const clay = Color(0xFFFF7657);
  static const clayDark = Color(0xFFE85F42);
  static const clayLight = Color(0xFFFFE4DB);

  static const bg = Color(0xFFFAF8F3);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF16211F);
  static const textSecondary = Color(0xFF5C6B67);
  static const border = Color(0xFFE7E2D6);

  static const success = Color(0xFF2E9E6D);
  static const danger = Color(0xFFE0483E);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [teal900, teal500],
  );
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

class AppRadius {
  AppRadius._();
  static const sm = 12.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const pill = 999.0;
}

class AppText {
  AppText._();

  static const _heading = 'Poppins';
  static const _body = 'Montserrat';

  static const display = TextStyle(
    fontFamily: _heading,
    fontWeight: FontWeight.w700,
    fontSize: 30,
    height: 1.15,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const h1 = TextStyle(
    fontFamily: _heading,
    fontWeight: FontWeight.w700,
    fontSize: 24,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const h2 = TextStyle(
    fontFamily: _heading,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const body = TextStyle(
    fontFamily: _body,
    fontWeight: FontWeight.w400,
    fontSize: 15,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const bodyMuted = TextStyle(
    fontFamily: _body,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static const label = TextStyle(
    fontFamily: _body,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const caption = TextStyle(
    fontFamily: _body,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.textSecondary,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Montserrat',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal500,
      primary: AppColors.teal500,
      secondary: AppColors.clay,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
    ),
    textTheme: const TextTheme(
      headlineMedium: AppText.display,
      headlineSmall: AppText.h1,
      titleLarge: AppText.h2,
      bodyLarge: AppText.body,
      bodyMedium: AppText.bodyMuted,
      labelLarge: AppText.label,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.clay,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: AppText.label.copyWith(color: Colors.white),
        elevation: 0,
      ),
    ),
  );
}
