import 'package:flutter/material.dart';

/// Paleta e tema do Lumora.
abstract final class LumoraColors {
  static const bgTop = Color(0xFF0B0F1E);
  static const bgBottom = Color(0xFF1B1038);
  static const sheet = Color(0xFF15152B);
  static const amber = Color(0xFFFFB347);
  static const orange = Color(0xFFFF6B35);

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amber, orange],
  );

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgBottom],
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LumoraColors.amber,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: LumoraColors.bgTop,
    sliderTheme: SliderThemeData(
      activeTrackColor: LumoraColors.amber,
      inactiveTrackColor: Colors.white12,
      thumbColor: Colors.white,
      overlayColor: LumoraColors.amber.withValues(alpha: .2),
      trackHeight: 6,
    ),
  );
}
