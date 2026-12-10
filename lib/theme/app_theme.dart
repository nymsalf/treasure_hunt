import 'package:flutter/material.dart';

/// Semua warna & gaya dipusatkan di sini supaya tampilan konsisten.
class AppColors {
  static const parchment = Color(0xFFF4E7CE);
  static const paper = Color(0xFFFFF8E1);
  static const darkBrown = Color(0xFF3E2723);
  static const brown = Color(0xFF5D4037);
  static const midBrown = Color(0xFF4E342E);
  static const gold = Color(0xFFFFD54F);
  static const amber = Color(0xFFFFA000);
  static const orange = Color(0xFFD84315);
  static const green = Color(0xFF2E7D32);
  static const red = Color(0xFFC62828);
  static const sand = Color(0xFFFFECB3);
}

class AppTheme {
  static const _fontFallback = ['Georgia', 'Cambria', 'serif'];

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brown,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBrown,
        foregroundColor: AppColors.sand,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cinzel',
          fontFamilyFallback: _fontFallback,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: AppColors.sand,
        ),
      ),
    );
  }

  static const TextStyle titleStyle = TextStyle(
    fontFamily: 'Cinzel',
    fontFamilyFallback: _fontFallback,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.5,
    color: AppColors.darkBrown,
  );
}

/// Tekstur kertas untuk kartu & latar.
const DecorationImage parchmentTexture = DecorationImage(
  image: AssetImage('assets/images/parchment.png'),
  repeat: ImageRepeat.repeat,
);

/// Transisi fade antarlayar.
Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
