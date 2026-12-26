<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFFC8456B);
  static const primaryDark = Color(0xFFA3304F);
  static const primarySoft = Color(0xFFFCEBF1);
  static const secondary = Color(0xFF1F8A85);
  static const secondarySoft = Color(0xFFE3F5F4);
  static const bg = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFF0DCE3);
  static const text = Color(0xFF2B1B22);
  static const textMuted = Color(0xFF6F5E66);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimarySoft = Color(0x33FFFFFF);
  static const disabled = Color(0xFFE6CFD8);

  static const riskLow = Color(0xFF1F8A5B);
  static const riskLowSoft = Color(0xFFE3F5EC);
  static const riskMedium = Color(0xFFB26A00);
  static const riskMediumSoft = Color(0xFFFDF1DC);
  static const riskHigh = Color(0xFFC73535);
  static const riskHighSoft = Color(0xFFFCE6E6);

  static const shadow = Color(0x1FC8456B);
}

class AppText {
  AppText._();

  static TextStyle _s(
    double size,
    FontWeight weight,
    double lineHeight,
    Color color,
  ) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      color: color,
    );
  }

  static TextStyle display({Color color = AppColors.text}) =>
      _s(28, FontWeight.w700, 36, color);
  static TextStyle h1({Color color = AppColors.text}) =>
      _s(24, FontWeight.w700, 32, color);
  static TextStyle h2({Color color = AppColors.text}) =>
      _s(20, FontWeight.w600, 28, color);
  static TextStyle h3({Color color = AppColors.text}) =>
      _s(16, FontWeight.w600, 24, color);
  static TextStyle body({Color color = AppColors.text}) =>
      _s(14, FontWeight.w400, 22, color);
  static TextStyle bodyMedium({Color color = AppColors.text}) =>
      _s(14, FontWeight.w500, 22, color);
  static TextStyle caption({Color color = AppColors.textMuted}) =>
      _s(12, FontWeight.w400, 18, color);
  static TextStyle button({Color color = AppColors.onPrimary}) =>
      _s(15, FontWeight.w600, 20, color);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.bg,
    );
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text);
    return base.copyWith(
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppText.caption(
            color: selected ? AppColors.primary : AppColors.textMuted,
          ).copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : AppColors.textMuted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        contentTextStyle: AppText.body(color: AppColors.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFFC8456B);
  static const primaryDark = Color(0xFFA3304F);
  static const primarySoft = Color(0xFFFCEBF1);
  static const secondary = Color(0xFF1F8A85);
  static const secondarySoft = Color(0xFFE3F5F4);
  static const bg = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFF0DCE3);
  static const text = Color(0xFF2B1B22);
  static const textMuted = Color(0xFF6F5E66);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimarySoft = Color(0x33FFFFFF);
  static const disabled = Color(0xFFE6CFD8);

  static const riskLow = Color(0xFF1F8A5B);
  static const riskLowSoft = Color(0xFFE3F5EC);
  static const riskMedium = Color(0xFFB26A00);
  static const riskMediumSoft = Color(0xFFFDF1DC);
  static const riskHigh = Color(0xFFC73535);
  static const riskHighSoft = Color(0xFFFCE6E6);

  static const shadow = Color(0x1FC8456B);
}

class AppText {
  AppText._();

  static TextStyle _s(
    double size,
    FontWeight weight,
    double lineHeight,
    Color color,
  ) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      color: color,
    );
  }

  static TextStyle display({Color color = AppColors.text}) =>
      _s(28, FontWeight.w700, 36, color);
  static TextStyle h1({Color color = AppColors.text}) =>
      _s(24, FontWeight.w700, 32, color);
  static TextStyle h2({Color color = AppColors.text}) =>
      _s(20, FontWeight.w600, 28, color);
  static TextStyle h3({Color color = AppColors.text}) =>
      _s(16, FontWeight.w600, 24, color);
  static TextStyle body({Color color = AppColors.text}) =>
      _s(14, FontWeight.w400, 22, color);
  static TextStyle bodyMedium({Color color = AppColors.text}) =>
      _s(14, FontWeight.w500, 22, color);
  static TextStyle caption({Color color = AppColors.textMuted}) =>
      _s(12, FontWeight.w400, 18, color);
  static TextStyle button({Color color = AppColors.onPrimary}) =>
      _s(15, FontWeight.w600, 20, color);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.bg,
    );
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text);
    return base.copyWith(
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppText.caption(
            color: selected ? AppColors.primary : AppColors.textMuted,
          ).copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : AppColors.textMuted,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        contentTextStyle: AppText.body(color: AppColors.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
