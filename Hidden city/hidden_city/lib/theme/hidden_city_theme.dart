import 'package:flutter/material.dart';

/// Hidden City palette, taken from the app icon and theme artwork.
class HC {
  HC._();

  static const cream = Color(0xFFFEF2DD);
  static const creamDark = Color(0xFFF6E2BF);
  static const purple = Color(0xFF6A2C91);
  static const purpleDeep = Color(0xFF2B0D3E);
  static const purpleLight = Color(0xFFC9A6E4);
  static const orange = Color(0xFFE8531B);
  static const amber = Color(0xFFF5A623);
  static const teal = Color(0xFF1E9C9A);
  static const green = Color(0xFF5E8C2F);
  static const brick = Color(0xFFC4501F);
  static const ink = Color(0xFF1A0A14);

  // Login / hero gradient: fresh green into blue.
  static const leaf = Color(0xFF2DBE6C);
  static const lagoon = Color(0xFF1AA6A6);
  static const sky = Color(0xFF2F80ED);

  /// Bright accents used to colour categories, chips and highlights.
  static const accents = [orange, teal, amber, green, purple];

  static Color accentFor(String key) =>
      accents[key.toLowerCase().hashCode.abs() % accents.length];

  /// Green -> teal -> blue, used behind the login and register screens.
  static const loginGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [leaf, lagoon, sky],
  );

  /// Purple -> orange -> amber, as in the artwork's splashes.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, orange, amber],
  );
}

ThemeData buildHiddenCityTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: HC.purple,
    onPrimary: HC.cream,
    primaryContainer: HC.purpleLight,
    onPrimaryContainer: HC.purpleDeep,
    secondary: HC.orange,
    onSecondary: Colors.white,
    secondaryContainer: HC.amber,
    onSecondaryContainer: HC.ink,
    tertiary: HC.teal,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFBFE6E2),
    onTertiaryContainer: Color(0xFF00403E),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: HC.cream,
    onSurface: HC.ink,
    onSurfaceVariant: HC.purpleDeep,
    surfaceContainerHighest: HC.creamDark,
    outline: HC.brick,
    outlineVariant: Color(0xFFE5C9A0),
    shadow: Colors.black,
    inverseSurface: HC.purpleDeep,
    onInverseSurface: HC.cream,
    inversePrimary: HC.amber,
  );

  const radius = BorderRadius.all(Radius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: HC.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: HC.purpleDeep,
      foregroundColor: HC.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: HC.amber),
      titleTextStyle: TextStyle(
        color: HC.cream,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: Color(0x33C4501F),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: HC.amber, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: HC.orange,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HC.orange,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HC.purple,
        side: const BorderSide(color: HC.purple, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: HC.teal,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: HC.orange,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: HC.purple),
      prefixIconColor: HC.teal,
      suffixIconColor: HC.purple,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HC.purpleLight, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HC.purpleLight, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HC.orange, width: 2.2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: HC.amber,
      elevation: 8,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? HC.purpleDeep : HC.purple,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? HC.orange : HC.purple,
          )),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: HC.orange,
      side: const BorderSide(color: HC.purpleLight),
      labelStyle: const TextStyle(color: HC.purpleDeep, fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: HC.orange),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: HC.purpleDeep,
      contentTextStyle: const TextStyle(color: HC.cream),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: const DividerThemeData(color: HC.creamDark),
    textTheme: Typography.blackMountainView.apply(
      bodyColor: HC.ink,
      displayColor: HC.purpleDeep,
    ),
  );
}
