import 'package:flutter/material.dart';

const primary = Color(0xFF9C3D2E);
const ink = Color(0xFF2A241E);
const sub = Color(0xFF8B8178);
const pageBg = Color(0xFFF6F3EE);
const cardBorder = Color(0xFFE7E0D4);
const chipBg = Color(0xFFEFE7DA);
const chipFg = Color(0xFF7A6A55);
const achievementGold = Color(0xFFA8801E);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary),
    scaffoldBackgroundColor: pageBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: pageBg,
      foregroundColor: ink,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFF2DFD7),
      surfaceTintColor: Colors.transparent,
    ),
  );
}
