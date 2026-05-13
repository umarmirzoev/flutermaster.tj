import 'package:flutter/material.dart';

/// Light / dark Material 3 themes aligned with existing brand green.
abstract final class AppThemes {
  static const Color _seed = Color(0xFF4CAF50);

  static ThemeData light(ColorScheme? override) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: override ?? scheme,
      scaffoldBackgroundColor: (override ?? scheme).surface,
      cardTheme: CardThemeData(
        color: (override ?? scheme).surfaceContainerLow,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: (override ?? scheme).surfaceContainerLow,
        foregroundColor: (override ?? scheme).onSurface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: (override ?? scheme).surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: (override ?? scheme).surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: (override ?? scheme).inverseSurface,
        contentTextStyle: TextStyle(color: (override ?? scheme).onInverseSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: (override ?? scheme).surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  static ThemeData dark(ColorScheme? override) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: const Color(0xFF0B0F16),
      surfaceContainerLowest: const Color(0xFF10151E),
      surfaceContainerLow: const Color(0xFF141A24),
      surfaceContainer: const Color(0xFF1A2230),
      surfaceContainerHigh: const Color(0xFF212B3B),
      surfaceContainerHighest: const Color(0xFF2C2C2C),
      outlineVariant: const Color(0xFF2D3748),
      onSurface: const Color(0xFFF5F7FB),
      onSurfaceVariant: const Color(0xFFB6C0D1),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: override ?? scheme,
      scaffoldBackgroundColor: (override ?? scheme).surface,
      cardTheme: CardThemeData(
        color: (override ?? scheme).surfaceContainerLow,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: (override ?? scheme).surfaceContainerLow,
        foregroundColor: (override ?? scheme).onSurface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: (override ?? scheme).surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: (override ?? scheme).surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: (override ?? scheme).inverseSurface,
        contentTextStyle: TextStyle(color: (override ?? scheme).onInverseSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: (override ?? scheme).surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
