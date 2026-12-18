import 'package:flutter/material.dart';

/// 추억앨범 컬러 팔레트 (보라 → 핑크)
class AppColors {
  static const purple = Color(0xFF7B3FE4);
  static const deepPurple = Color(0xFF4C1D95);
  static const pink = Color(0xFFEC4899);
  static const hotPink = Color(0xFFF43F8E);
  static const softPink = Color(0xFFFCE7F3);
  static const lavender = Color(0xFFF7F3FF);
  static const ink = Color(0xFF1F1530);
  static const muted = Color(0xFF8A7FA3);

  static const LinearGradient main = LinearGradient(
    colors: [Color(0xFF7B3FE4), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient soft = LinearGradient(
    colors: [Color(0xFFEDE4FF), Color(0xFFFFE4F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 앨범 카드용 그라데이션 세트
  static const List<LinearGradient> albumGradients = [
    LinearGradient(colors: [Color(0xFF7B3FE4), Color(0xFFEC4899)]),
    LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)]),
    LinearGradient(colors: [Color(0xFFF472B6), Color(0xFFFB923C)]),
    LinearGradient(colors: [Color(0xFFA855F7), Color(0xFFF0ABFC)]),
    LinearGradient(colors: [Color(0xFFDB2777), Color(0xFF9333EA)]),
    LinearGradient(colors: [Color(0xFF6D28D9), Color(0xFF22D3EE)]),
  ];
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.purple,
    primary: AppColors.purple,
    secondary: AppColors.pink,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.lavender,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        letterSpacing: -0.5,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.softPink,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.purple : AppColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.purple : AppColors.muted,
        );
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.pink : null,
      ),
    ),
  );
}
