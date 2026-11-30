import 'package:flutter/material.dart';

abstract final class RoadmapTheme {
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final primary = Color(dark ? 0xFFC4B5FD : 0xFF5B21B6);
    final background = Color(dark ? 0xFF161021 : 0xFFF8F5FF);
    final surface = Color(dark ? 0xFF241B34 : 0xFFFFFFFF);
    final text = Color(dark ? 0xFFF5F0FC : 0xFF251A36);
    final muted = Color(dark ? 0xFFBAAEC9 : 0xFF625471);
    final border = Color(dark ? 0xFF443653 : 0xFFDED5EA);
    final soft = Color(dark ? 0xFF3C2A55 : 0xFFE8DDFB);
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6D28D9), brightness: brightness).copyWith(
      primary: primary, onPrimary: Color(dark ? 0xFF251A36 : 0xFFFFFFFF),
      surface: surface, onSurface: text, onSurfaceVariant: muted,
      outline: border, outlineVariant: border,
      secondaryContainer: soft, onSecondaryContainer: primary,
    );
    return ThemeData(useMaterial3: true, colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerColor: border,
      appBarTheme: AppBarTheme(backgroundColor: surface, foregroundColor: text, elevation: 0, scrolledUnderElevation: 0),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: surface, indicatorColor: soft),
      navigationRailTheme: NavigationRailThemeData(backgroundColor: surface, indicatorColor: soft,
        selectedIconTheme: IconThemeData(color: primary), selectedLabelTextStyle: TextStyle(color: primary, fontWeight: FontWeight.w600)),
    );
  }
}
