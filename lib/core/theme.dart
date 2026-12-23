import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF241C4A);
  static const inkSoft = Color(0xFF6E6690);
  static const purple = Color(0xFF6C4DF6);
  static const purpleDeep = Color(0xFF4B32C3);
  static const purpleSoft = Color(0xFFEDE7FF);
  static const mint = Color(0xFF2EC4B6);
  static const sun = Color(0xFFFFB703);
  static const coral = Color(0xFFFF6B6B);
  static const sky = Color(0xFF4EA8DE);
  static const pink = Color(0xFFF15BB5);
  static const bgTop = Color(0xFFF9F5FF);
  static const bgBottom = Color(0xFFEFF6FF);
  static const path = Color(0xFFCFC3F5);

  static const List<Color> avatarPalette = [
    Color(0xFF6C4DF6),
    Color(0xFF2EC4B6),
    Color(0xFFFFB703),
    Color(0xFFFF6B6B),
    Color(0xFF4EA8DE),
    Color(0xFF9B5DE5),
    Color(0xFF00BBF9),
    Color(0xFFF15BB5),
  ];
}

class AppTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Tajawal',
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple, primary: AppColors.purple),
      scaffoldBackgroundColor: AppColors.bgTop,
    );
    final text = base.textTheme.apply(
      fontFamily: 'Tajawal',
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    return base.copyWith(
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}
