import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Professional University Theme Configuration
class AppTheme {
  // ========== COLORS (University Institutional) ==========

  // Primary – Deep Navy (authoritative, academic)
  static const primaryColor = Color(0xFF1B3A5C);
  static const primaryDark = Color(0xFF0F2640);
  static const primaryLight = Color(0xFF2C5282);

  // Accent – Gold (prestigious, traditional)
  static const accentColor = Color(0xFFC8A951);
  static const accentLight = Color(0xFFE8D5A0);

  // Status Colors (muted, professional)
  static const successColor = Color(0xFF2E7D6F);
  static const warningColor = Color(0xFFD4A843);
  static const errorColor = Color(0xFFC0392B);
  static const infoColor = Color(0xFF3A7BD5);

  // Light Mode
  static const lightBackground = Color(0xFFF5F6FA);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightText = Color(0xFF1A1D26);
  static const lightTextSecondary = Color(0xFF5A6070);
  static const lightBorder = Color(0xFFDDE1E9);

  // Dark Mode
  static const darkBackground = Color(0xFF0D1117);
  static const darkCard = Color(0xFF161B22);
  static const darkText = Color(0xFFF0F2F5);
  static const darkTextSecondary = Color(0xFF8B949E);
  static const darkBorder = Color(0xFF30363D);

  // ========== SHADOWS ==========

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: primaryColor.withOpacity(0.2),
      blurRadius: 8,
      offset: const Offset(0, 3),
    ),
  ];

  // ========== SPACING ==========

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;

  // ========== BORDER RADIUS ==========

  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusPill = 999.0;

  // ========== TEXT STYLES ==========

  static TextStyle get h1 => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle get h2 => GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.3,
  );

  static TextStyle get h3 =>
      GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4);

  static TextStyle get h4 =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4);

  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: lightTextSecondary,
  );

  // ========== THEME DATA ==========

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: lightBackground,
    cardColor: lightCard,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      secondary: accentColor,
      surface: lightCard,
      error: errorColor,
    ),

    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: primaryDark,
      foregroundColor: Colors.white,
      titleTextStyle: h2.copyWith(color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
      ),
      color: lightCard,
    ),

    textTheme: TextTheme(
      displayLarge: h1,
      displayMedium: h2,
      displaySmall: h3,
      headlineMedium: h4,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: button,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: lightCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingM,
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: primaryColor,
      unselectedItemColor: lightTextSecondary,
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    dividerColor: lightBorder,
    dividerTheme: const DividerThemeData(color: lightBorder, thickness: 1),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: darkBackground,
    cardColor: darkCard,
    colorScheme: const ColorScheme.dark(
      primary: primaryLight,
      secondary: accentColor,
      surface: darkCard,
      error: errorColor,
    ),

    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: darkCard,
      foregroundColor: darkText,
      titleTextStyle: h2.copyWith(color: darkText),
      iconTheme: const IconThemeData(color: darkText),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
        side: BorderSide(color: darkBorder, width: 1),
      ),
      color: darkCard,
    ),

    textTheme: TextTheme(
      displayLarge: h1.copyWith(color: darkText),
      displayMedium: h2.copyWith(color: darkText),
      displaySmall: h3.copyWith(color: darkText),
      headlineMedium: h4.copyWith(color: darkText),
      bodyLarge: bodyLarge.copyWith(color: darkText),
      bodyMedium: bodyMedium.copyWith(color: darkText),
      bodySmall: bodySmall.copyWith(color: darkTextSecondary),
      labelLarge: button.copyWith(color: darkText),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: BorderSide(color: darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusM),
        borderSide: const BorderSide(color: primaryLight, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingM,
        vertical: spacingM,
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryLight,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: primaryLight,
      unselectedItemColor: darkTextSecondary,
      backgroundColor: darkCard,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    dividerColor: darkBorder,
    dividerTheme: const DividerThemeData(color: darkBorder, thickness: 1),
  );
}
