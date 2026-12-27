import 'package:flutter/material.dart';

/// Centralized Neobrutalism design tokens (Cobalt & Sunflower, light theme).
class AppTheme {
  // Brand Palette (Primary)
  static const Color backgroundColor = Color(0xFFF7F5EF); // --color-background
  static const Color surfaceColor = Color(0xFFFFFFFF); // --color-surface
  static const Color foregroundColor = Color(0xFF16161D); // --color-foreground
  static const Color primaryColor = Color(0xFF3D4BE0); // --color-primary
  static const Color primaryHover = Color(0xFF2E39B8); // --color-primary-hover
  static const Color secondaryColor = Color(0xFFFFD23F); // --color-secondary
  static const Color accentColor = Color(0xFFFF7A59); // --color-accent

  // Supporting Colors
  static const Color textPrimary = foregroundColor;
  static const Color textSecondary = Color(0xFF5C5B66); // --color-muted
  static const Color borderColor = foregroundColor; // --color-border
  static const Color cardColor = surfaceColor;
  static const Color primarySoft = Color(0xFFE7E9FF); // --color-soft
  static const Color softColor = Color(0xFFE7E9FF); // --color-soft
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color successColor = Color(0xFF18794E); // --color-success
  static const Color warningColor = Color(0xFFA85B00); // --color-warning
  static const Color errorColor = Color(0xFFCC2F3C); // --color-danger
  static const Color codeSurface = Color(0xFF1A1B26); // Deep navy terminal

  // Optional pop accents (use sparingly)
  static const Color limeAccent = Color(0xFFC6F45D);
  static const Color electricBlue = Color(0xFF4CC9F0);

  // Soft tinted semantic surfaces
  static const Color successSoft = Color(0xFFDDF3E6);
  static const Color warningSoft = Color(0xFFFFEDC2);
  static const Color errorSoft = Color(0xFFFFE2E4);
  static const Color secondarySoft = Color(0xFFFFF3C2);

  // Radii from design.md
  static const double radiusCard = 12;
  static const double radiusButton = 8;
  static const double radiusInput = 8;
  static const double radiusBadge = 6;
  static const double radiusModal = 14;

  // Borders
  static const double borderWidth = 2;
  static const double borderWidthThick = 3;

  // Hard offset shadows with zero blur
  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: foregroundColor,
      offset: Offset(3, 3),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadow = [
    BoxShadow(
      color: foregroundColor,
      offset: Offset(5, 5),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      color: foregroundColor,
      offset: Offset(7, 7),
      blurRadius: 0,
    ),
  ];

  static BoxDecoration brutalBox({
    Color color = surfaceColor,
    double radius = radiusCard,
    double borderWidth = borderWidth,
    List<BoxShadow> boxShadow = shadowSm,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: boxShadow,
    );
  }

  static ThemeData get lightTheme {
    final baseText = ThemeData.light().textTheme.apply(
          bodyColor: textPrimary,
          displayColor: textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        onPrimary: whiteColor,
        primaryContainer: softColor,
        onPrimaryContainer: foregroundColor,
        secondary: secondaryColor,
        onSecondary: foregroundColor,
        secondaryContainer: secondarySoft,
        onSecondaryContainer: foregroundColor,
        surface: surfaceColor,
        onSurface: foregroundColor,
        error: errorColor,
        onError: whiteColor,
        outline: borderColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      textTheme: baseText.copyWith(
        headlineLarge: baseText.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: textPrimary,
        ),
        headlineMedium: baseText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: textPrimary,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: textPrimary,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: textPrimary,
          height: 1.4,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          color: textSecondary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderColor,
        thickness: 1.5,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: whiteColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: borderColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: borderColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: primaryColor, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: errorColor, width: borderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: const BorderSide(color: errorColor, width: 2.5),
        ),
        labelStyle: const TextStyle(
          color: textSecondary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: whiteColor,
          disabledBackgroundColor: softColor,
          disabledForegroundColor: textSecondary,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
            side: const BorderSide(color: borderColor, width: borderWidth),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: whiteColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
            side: const BorderSide(color: borderColor, width: borderWidth),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surfaceColor,
          foregroundColor: foregroundColor,
          side: const BorderSide(color: borderColor, width: borderWidth),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryColor,
        disabledColor: softColor,
        side: const BorderSide(color: borderColor, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBadge),
        ),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: foregroundColor,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: whiteColor,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: whiteColor,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton),
          side: const BorderSide(color: borderColor, width: borderWidth),
        ),
        extendedTextStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusModal),
          side: const BorderSide(color: borderColor, width: borderWidthThick),
        ),
        titleTextStyle: const TextStyle(
          color: foregroundColor,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusModal)),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: foregroundColor,
        contentTextStyle: const TextStyle(
          color: backgroundColor,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusButton),
          side: const BorderSide(color: secondaryColor, width: 1.5),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return whiteColor;
          return foregroundColor;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return softColor;
        }),
        trackOutlineColor: WidgetStateProperty.all(borderColor),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surfaceColor,
          foregroundColor: foregroundColor,
          selectedBackgroundColor: primaryColor,
          selectedForegroundColor: whiteColor,
          side: const BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}