import 'package:flutter/material.dart';

import 'package:alkheir_mosque/ui/themes/app_color.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:alkheir_mosque/ui/ui_constants.dart';

/// المصدر الوحيد لـ ThemeData (فاتح وداكن) — يُبنى من رموز [AppColors].
ThemeData buildAppTheme(AppColors c, Brightness brightness) {
  TextStyle s(double size, FontWeight w, Color color, [double? height]) =>
      TextStyle(
        fontFamily: UIConstants.fontFamily,
        fontSize: size,
        fontWeight: w,
        color: color,
        height: height,
      );

  // سلّم الخطوط: لا نص أقل من 12.
  final textTheme = TextTheme(
    displayLarge: s(FontSize.displayLarge, FontWeight.w700, c.textPrimary, 1.2),
    displayMedium: s(FontSize.display, FontWeight.w700, c.textPrimary, 1.25),
    displaySmall: s(FontSize.displaySmall, FontWeight.w700, c.textPrimary, 1.3),
    headlineLarge:
        s(FontSize.headlineLarge, FontWeight.w700, c.textPrimary, 1.3),
    headlineMedium: s(FontSize.headline, FontWeight.w700, c.textPrimary, 1.35),
    headlineSmall:
        s(FontSize.headlineSmall, FontWeight.w700, c.textPrimary, 1.35),
    titleLarge: s(FontSize.title, FontWeight.w700, c.textPrimary, 1.4),
    titleMedium: s(FontSize.bodyLarge, FontWeight.w600, c.textPrimary, 1.4),
    titleSmall: s(FontSize.body, FontWeight.w600, c.textSecondary, 1.4),
    bodyLarge: s(FontSize.bodyLarge, FontWeight.w400, c.textPrimary, 1.55),
    bodyMedium: s(FontSize.body, FontWeight.w400, c.textPrimary, 1.5),
    bodySmall: s(FontSize.caption, FontWeight.w400, c.textMuted, 1.45),
    labelLarge: s(FontSize.body, FontWeight.w700, c.textPrimary),
    labelMedium: s(FontSize.label, FontWeight.w600, c.textSecondary),
    labelSmall: s(FontSize.caption, FontWeight.w600, c.textMuted),
  );

  final radius12 = BorderRadius.circular(UIConstants.radiusMedium);
  OutlineInputBorder outline(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius12,
        borderSide: BorderSide(color: color, width: width),
      );
  final buttonShape = RoundedRectangleBorder(borderRadius: radius12);
  final buttonText = s(FontSize.title, FontWeight.w600, c.onPrimary);

  // منتقيات التاريخ والوقت: نفس شكل الحوارات + أيام/سنوات بألوان الهوية.
  final pickerShape = RoundedRectangleBorder(
    borderRadius: UIConstants.borderRadiusXLarge,
    side: BorderSide(color: c.border),
  );
  final pickerFg = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.selected)) return c.onPrimary;
    if (states.contains(WidgetState.disabled)) {
      return c.textMuted.withValues(alpha: 0.5);
    }
    return c.textPrimary;
  });
  final pickerBg = WidgetStateProperty.resolveWith<Color?>((states) =>
      states.contains(WidgetState.selected) ? c.primary : Colors.transparent);
  final pickerOverlay = WidgetStateProperty.resolveWith<Color?>((states) =>
      states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
          ? c.primary.withValues(alpha: 0.10)
          : null);
  final pickerCancel = TextButton.styleFrom(foregroundColor: c.textSecondary);
  final pickerConfirm = TextButton.styleFrom(foregroundColor: c.primary);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: UIConstants.fontFamily,
    primaryColor: c.primary,
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF006B2D),
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.divider,
      error: c.errorText,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      backgroundColor: c.surface,
      foregroundColor: c.textPrimary,
      titleTextStyle: s(FontSize.headlineSmall, FontWeight.w700, c.textPrimary),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(UIConstants.radiusLarge),
        side: BorderSide(color: c.border),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 0,
        minimumSize: const Size(48, 48),
        padding: UIConstants.buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 48),
        padding: UIConstants.buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primary,
        minimumSize: const Size(48, 48),
        padding: UIConstants.buttonPadding,
        side: BorderSide(color: c.primary),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primary,
        minimumSize: const Size(48, 48),
        textStyle: s(FontSize.bodyLarge, FontWeight.w600, c.primary),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: outline(c.border),
      enabledBorder: outline(c.border),
      focusedBorder: outline(c.primary, 1.5),
      errorBorder: outline(c.errorText),
      focusedErrorBorder: outline(c.errorText, 1.5),
      labelStyle: s(FontSize.body, FontWeight.w400, c.textSecondary),
      hintStyle: s(FontSize.body, FontWeight.w400, c.textMuted),
      helperStyle: s(FontSize.caption, FontWeight.w400, c.textMuted),
      errorStyle: s(FontSize.caption, FontWeight.w500, c.errorText),
      prefixIconColor: c.textSecondary,
      suffixIconColor: c.textSecondary,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.primary.withValues(alpha: 0.10),
      selectedColor: c.primary,
      labelStyle: s(FontSize.label, FontWeight.w600, c.textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      side: BorderSide.none,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.primary,
      unselectedLabelColor: c.textMuted,
      indicatorColor: c.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: s(FontSize.body, FontWeight.w700, c.primary),
      unselectedLabelStyle: s(FontSize.body, FontWeight.w400, c.textMuted),
      dividerColor: c.divider,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: c.surface,
      indicatorColor: c.primary.withValues(alpha: 0.14),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            size: 24,
            color:
                states.contains(WidgetState.selected) ? c.primary : c.textMuted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return s(FontSize.caption, selected ? FontWeight.w700 : FontWeight.w500,
            selected ? c.primary : c.textMuted);
      }),
    ),
    // Off state needs ≥3:1 against the surface (default outline is ~1.2:1).
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.onPrimary : c.textMuted),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.primary : c.field),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? Colors.transparent
              : c.textMuted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius12),
      contentTextStyle: s(FontSize.body, FontWeight.w500, Colors.white),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: UIConstants.borderRadiusXLarge,
        side: BorderSide(color: c.border),
      ),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: c.border,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(UIConstants.radiusXLarge)),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: pickerShape,
      headerBackgroundColor: c.primary,
      headerForegroundColor: c.onPrimary,
      headerHeadlineStyle:
          textTheme.headlineSmall?.copyWith(color: c.onPrimary),
      headerHelpStyle: textTheme.labelMedium?.copyWith(color: c.onPrimary),
      weekdayStyle: textTheme.labelMedium?.copyWith(color: c.textMuted),
      dayStyle: textTheme.bodyMedium,
      yearStyle: textTheme.bodyLarge,
      dayForegroundColor: pickerFg,
      dayBackgroundColor: pickerBg,
      dayOverlayColor: pickerOverlay,
      dayShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: UIConstants.borderRadiusMedium)),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.onPrimary : c.primary),
      todayBackgroundColor: pickerBg,
      todayBorder: BorderSide(color: c.primary, width: 1.5),
      yearForegroundColor: pickerFg,
      yearBackgroundColor: pickerBg,
      yearOverlayColor: pickerOverlay,
      yearShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: UIConstants.borderRadiusMedium)),
      rangePickerBackgroundColor: c.surface,
      rangePickerSurfaceTintColor: Colors.transparent,
      rangePickerHeaderBackgroundColor: c.primary,
      rangePickerHeaderForegroundColor: c.onPrimary,
      rangeSelectionBackgroundColor: c.primary.withValues(alpha: 0.14),
      dividerColor: c.divider,
      cancelButtonStyle: pickerCancel,
      confirmButtonStyle: pickerConfirm,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shape: pickerShape,
      helpTextStyle: textTheme.labelMedium,
      hourMinuteShape:
          RoundedRectangleBorder(borderRadius: UIConstants.borderRadiusMedium),
      hourMinuteColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? c.primary.withValues(alpha: 0.14)
              : c.field),
      hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.primary : c.textPrimary),
      hourMinuteTextStyle: textTheme.displayMedium,
      dayPeriodShape:
          RoundedRectangleBorder(borderRadius: UIConstants.borderRadiusMedium),
      dayPeriodBorderSide: BorderSide(color: c.border),
      dayPeriodColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? c.primary.withValues(alpha: 0.14)
              : Colors.transparent),
      dayPeriodTextColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.primary : c.textSecondary),
      dayPeriodTextStyle: textTheme.labelLarge,
      dialBackgroundColor: c.field,
      dialHandColor: c.primary,
      dialTextColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.selected) ? c.onPrimary : c.textPrimary),
      dialTextStyle: textTheme.bodyLarge,
      entryModeIconColor: c.textSecondary,
      cancelButtonStyle: pickerCancel,
      confirmButtonStyle: pickerConfirm,
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    extensions: <ThemeExtension<dynamic>>[c],
  );
}
