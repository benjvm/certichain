import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final corners = BorderRadius.circular(AppRadius.md);
    final shape = RoundedRectangleBorder(borderRadius: corners);
    final sheet = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
    );
    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: corners,
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      fontFamily: AppTypography.family,
      fontFamilyFallback: const ['Roboto', 'Arial'],
      colorScheme: const ColorScheme.light(
        primary: AppColors.brandPrimary,
        onPrimary: AppColors.surface,
        primaryContainer: AppColors.brandPrimaryLight,
        onPrimaryContainer: AppColors.ink,
        secondary: AppColors.institutionAccent,
        secondaryContainer: AppColors.institutionLight,
        onSecondaryContainer: AppColors.ink,
        tertiary: AppColors.warningText,
        surface: AppColors.surface,
        surfaceContainer: AppColors.background,
        surfaceContainerHighest: AppColors.muted,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.fieldBorder,
        outlineVariant: AppColors.border,
        error: AppColors.errorText,
        errorContainer: AppColors.errorLight,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: AppTypography.textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransition(),
          TargetPlatform.windows: AppPageTransition(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTypography.topBarTitle,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          foregroundColor: AppColors.brandPrimary,
          disabledForegroundColor: AppColors.textSecondary,
          textStyle: AppTypography.bodyMedium.copyWith(
            fontFamily: AppTypography.family,
            fontWeight: FontWeight.w600,
          ),
          shape: shape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: AppTypography.button,
          shape: shape,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: const BorderSide(color: AppColors.border)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: sheet,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColors.ink,
          fontFamily: AppTypography.family,
        ),
        contentTextStyle: AppTypography.body.copyWith(
          color: AppColors.textPrimary,
          fontFamily: AppTypography.family,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          fontFamily: AppTypography.family,
          color: AppColors.surface,
        ),
        shape: shape,
        elevation: 0,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        shape: shape,
        elevation: 3,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        shape: sheet,
        headerBackgroundColor: AppColors.brandPrimaryLight,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brandPrimary,
        linearTrackColor: AppColors.muted,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.symmetric(vertical: 12),
        expandedAlignment: Alignment.centerLeft,
        shape: Border(),
        collapsedShape: Border(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
        hintStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
        helperStyle: AppTypography.caption,
        floatingLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        errorStyle: AppTypography.caption.copyWith(color: AppColors.errorText),
        errorMaxLines: 5,
        helperMaxLines: 5,
        border: outline(AppColors.fieldBorder),
        enabledBorder: outline(AppColors.fieldBorder),
        focusedBorder: outline(AppColors.brandPrimary, 2),
        errorBorder: outline(AppColors.errorText),
        focusedErrorBorder: outline(AppColors.errorText, 2),
      ),
    );
  }
}
