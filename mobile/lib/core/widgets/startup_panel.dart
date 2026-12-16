import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'certichain_logo.dart';

/// Public entry, startup feedback and configuration errors remain navigable.
class StartupPanel extends StatelessWidget {
  const StartupPanel({
    required this.message,
    required this.actions,
    this.title,
    super.key,
  });
  final String? title;
  final String message;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Seal(size: 96, color: AppColors.brandPrimary),
                const SizedBox(height: AppSpacing.xxl),
                if (title != null) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: AppTypography.greeting,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: AppTypography.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
