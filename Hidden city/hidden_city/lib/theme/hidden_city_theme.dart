import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Hidden City palette, taken from the app icon and theme artwork.
class HC {
  HC._();

  static const cream = Color(0xFFFEF2DD);
  static const creamDark = Color(0xFFF6E2BF);
  static const purple = Color(0xFF6A2C91);
  static const purpleDeep = Color(0xFF2B0D3E);

  /// Light lilac purple for the search area, filter chips and bottom bar.
  static const lilac = Color(0xFFA982CA);
  static const lilacLight = Color(0xFFB997D8);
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

  // Deeper green / teal / blue for bars, so white text stays readable.
  static const barGreen = Color(0xFF12A15B);
  static const barTeal = Color(0xFF0F8F9A);
  static const barBlue = Color(0xFF2368D8);
  static const ocean = Color(0xFF0A7D8C);

  /// Text typed into form fields: larger and darker for readability.
  static const fieldText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0B2F3A),
  );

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

  /// Strong green -> teal -> blue for the app bar and bottom navigation.
  static const barGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [barGreen, barTeal, barBlue],
  );

  /// Soft mint -> sky page background so text and cards stay readable.
  static const softGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDDF7EA), Color(0xFFD3ECFB)],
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
    primary: HC.ocean,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFBFEBE3),
    onPrimaryContainer: Color(0xFF053B44),
    secondary: HC.orange,
    onSecondary: Colors.white,
    secondaryContainer: HC.amber,
    onSecondaryContainer: HC.ink,
    tertiary: HC.purple,
    onTertiary: Colors.white,
    tertiaryContainer: HC.purpleLight,
    onTertiaryContainer: HC.purpleDeep,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: Color(0xFFF4FCF9),
    onSurface: HC.ink,
    onSurfaceVariant: Color(0xFF0B4A55),
    surfaceContainerHighest: Color(0xFFD6F0E8),
    outline: Color(0xFF5FB8B0),
    outlineVariant: Color(0xFFBFE3DA),
    shadow: Colors.black,
    inverseSurface: HC.purpleDeep,
    onInverseSurface: HC.cream,
    inversePrimary: HC.amber,
  );

  const radius = BorderRadius.all(Radius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFEAF8F3),
    appBarTheme: const AppBarTheme(
      backgroundColor: HC.barTeal,
      foregroundColor: Colors.white,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: Color(0x330F8F9A),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: Color(0xFF8FD3C4), width: 1.5),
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
        foregroundColor: HC.ocean,
        side: const BorderSide(color: HC.ocean, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: HC.ocean,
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
      labelStyle: const TextStyle(
        color: Color(0xFF0B4A55),
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: const TextStyle(
        color: HC.ocean,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      hintStyle: const TextStyle(color: Color(0xFF4A6B73), fontSize: 16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIconColor: HC.teal,
      suffixIconColor: HC.ocean,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF4FB3A6), width: 1.8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF4FB3A6), width: 1.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HC.orange, width: 2.2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      indicatorColor: HC.amber,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? HC.purpleDeep : Colors.white,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 13,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: Colors.white,
          )),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: HC.orange,
      side: const BorderSide(color: Color(0xFF8FD3C4)),
      labelStyle: const TextStyle(color: Color(0xFF0B4A55), fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: HC.ocean,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: HC.ink,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 15,
        height: 1.3,
        color: Color(0xFF2B4F58),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: HC.orange),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: HC.purpleDeep,
      contentTextStyle: const TextStyle(color: HC.cream),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFCDE9E1)),
    textTheme: Typography.blackMountainView.apply(
      bodyColor: HC.ink,
      displayColor: Color(0xFF073B45),
    ),
  );
}
