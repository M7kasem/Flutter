import 'package:flutter/material.dart';

class AppTheme {
  // Spacing & sizing
  static const double cardPadding = 20;
  static const double elementSpacing = cardPadding * 0.5;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static final BorderRadius cardRadius = BorderRadius.circular(14);
  static const double iconSize = cardPadding;
  static const double buttonHeight = 50;

  static Size size(BuildContext context) => MediaQuery.of(context).size;

  // Colors
  static const Color black = Color(0xFF141416);
  static const Color blackLight = Color(0xFF292031);
  static const Color orange = Color(0xFFFFBD69);
  static const Color orangeDark = Color(0xFFFF7565);
  static const Color white = Color(0xFFFFFFFF);
  static const Color red = Color(0xFFFF6363);
  static const Color purple = Color(0xFF543864);
  static const Color purpleDark = Color(0xFF221C29);
  static const Color darkBlue = Color(0xFF202040);
  static const Color grey = Color(0xFF8C8C9E);
  static const Color darkBlueLight = Color(0xFF382843);

  // Material 3 TextTheme preserving FODA typography
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 34.0,
      letterSpacing: -0.5,
      color: orange,
      fontWeight: FontWeight.w700,
    ),
    displayMedium: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 26.0,
      letterSpacing: -0.25,
      color: white,
      fontWeight: FontWeight.w600,
    ),
    displaySmall: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 21.2,
      color: white,
      fontWeight: FontWeight.w600,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 20.4,
      color: white,
      fontWeight: FontWeight.w500,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 18.0,
      color: white,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 17.0,
      letterSpacing: 0.25,
      color: white,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 15.3,
      letterSpacing: 0.15,
      color: white,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 12.5,
      letterSpacing: 0.1,
      color: white,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 14.0,
      letterSpacing: 0.25,
      color: white,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 12.5,
      letterSpacing: 0.25,
      color: white,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 11.0,
      letterSpacing: 0.4,
      color: grey,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontFamily: 'OpenSans',
      fontSize: 16.0,
      letterSpacing: 0.4,
      color: white,
      fontWeight: FontWeight.w600,
    ),
  );

  static ThemeData theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: black,
    primaryColor: red,
    colorScheme: const ColorScheme.dark(
      primary: red,
      secondary: orange,
      surface: blackLight,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: white),
      titleTextStyle: TextStyle(
        fontFamily: 'OpenSans',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: white,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: blackLight,
      filled: true,
      labelStyle: textTheme.bodyMedium?.copyWith(color: orange),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: white.withValues(alpha: 0.65),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: cardPadding,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: darkBlueLight),
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: darkBlueLight),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: orange, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: red),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: red, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    textTheme: textTheme,
    textSelectionTheme: const TextSelectionThemeData(cursorColor: orange),
  );
}
