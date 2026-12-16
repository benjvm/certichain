import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const family = 'Inter';

  // Reserve the serif face for the credential, identity and primary headings.
  static const display = TextStyle(
    fontFamily: 'Lora',
    fontSize: 34,
    height: 1.16,
    letterSpacing: -1.15,
    fontVariations: [FontVariation.weight(570)],
    color: AppColors.ink,
  );
  static final h1 = display.copyWith(fontSize: 31);
  static final greeting = display.copyWith(fontSize: 27, letterSpacing: -.8);
  static final credential = display.copyWith(
    fontSize: 24,
    height: 1.2,
    letterSpacing: -.5,
  );
  static const h2 = TextStyle(
    fontSize: 24,
    height: 1.26,
    fontWeight: FontWeight.w700,
    letterSpacing: -.85,
  );
  static const h3 = TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -.55,
  );
  static const sectionTitle = TextStyle(
    fontSize: 18,
    height: 1.32,
    fontWeight: FontWeight.w600,
    letterSpacing: -.5,
    color: AppColors.ink,
  );
  static const topBarTitle = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.28,
    fontWeight: FontWeight.w600,
    letterSpacing: -.4,
    color: AppColors.ink,
  );
  static const cardTitle = TextStyle(
    fontSize: 16,
    height: 1.34,
    fontWeight: FontWeight.w600,
    letterSpacing: -.3,
  );
  static const navigation = TextStyle(
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const button = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.38,
    fontWeight: FontWeight.w600,
    letterSpacing: -.2,
  );
  static const bodyLarge = TextStyle(fontSize: 16, height: 1.46);
  static const body = TextStyle(fontSize: 14, height: 1.5);
  static const bodyMedium = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
  );
  static const label = TextStyle(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );
  static const caption = TextStyle(
    fontSize: 13,
    height: 1.42,
    color: AppColors.textSecondary,
  );
  static const eyebrow = TextStyle(
    fontSize: 11,
    height: 1.45,
    letterSpacing: 1.35,
    fontWeight: FontWeight.w700,
    color: AppColors.brandPrimary,
  );
  static final textTheme =
      const TextTheme(
            headlineMedium: h2,
            headlineSmall: h3,
            titleLarge: h3,
            titleMedium: cardTitle,
            titleSmall: sectionTitle,
            bodyLarge: bodyLarge,
            bodyMedium: body,
            bodySmall: caption,
            labelLarge: button,
            labelMedium: label,
            labelSmall: navigation,
          )
          .apply(
            fontFamily: family,
            bodyColor: AppColors.textPrimary,
            displayColor: AppColors.textPrimary,
          )
          .copyWith(displayLarge: display, headlineLarge: h1);
}
