import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

ThemeData ledgerTheme(Brightness brightness) {
  final base = ThemeData(
    colorSchemeSeed: const Color(0xff125e49),
    brightness: brightness,
    useMaterial3: true,
  );
  // Material typography uses logical pixels. The design draft is at 2×.
  final typography = base.textTheme;
  final text = typography.copyWith(
    displayLarge: typography.displayLarge?.copyWith(fontSize: 114.sp),
    displayMedium: typography.displayMedium?.copyWith(fontSize: 90.sp),
    displaySmall: typography.displaySmall?.copyWith(fontSize: 72.sp),
    headlineLarge: typography.headlineLarge?.copyWith(fontSize: 64.sp),
    headlineMedium: typography.headlineMedium?.copyWith(fontSize: 56.sp),
    headlineSmall: typography.headlineSmall?.copyWith(fontSize: 48.sp),
    titleLarge: typography.titleLarge?.copyWith(fontSize: 44.sp),
    titleMedium: typography.titleMedium?.copyWith(fontSize: 32.sp),
    titleSmall: typography.titleSmall?.copyWith(fontSize: 28.sp),
    bodyLarge: typography.bodyLarge?.copyWith(fontSize: 32.sp),
    bodyMedium: typography.bodyMedium?.copyWith(fontSize: 28.sp),
    bodySmall: typography.bodySmall?.copyWith(fontSize: 24.sp),
    labelLarge: typography.labelLarge?.copyWith(fontSize: 28.sp),
    labelMedium: typography.labelMedium?.copyWith(fontSize: 24.sp),
    labelSmall: typography.labelSmall?.copyWith(fontSize: 22.sp),
  );
  final radius = BorderRadius.circular(24.r);
  final iconSize = 48.r.clamp(20.0, 30.0);
  return base.copyWith(
    textTheme: text,
    iconTheme: base.iconTheme.copyWith(size: iconSize),
    appBarTheme: AppBarTheme(
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(size: iconSize),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(0, 96.h.clamp(48.0, 64.0)),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: text.bodyLarge,
      contentPadding: EdgeInsets.symmetric(vertical: 24.h),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 160.h.clamp(72.0, 96.0),
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      iconTheme: WidgetStatePropertyAll(IconThemeData(size: iconSize)),
    ),
  );
}
