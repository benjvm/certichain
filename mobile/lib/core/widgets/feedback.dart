import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

enum NoticeTone { info, success, warning, error }

class Notice extends StatelessWidget {
  const Notice(this.message, {this.tone = NoticeTone.info, super.key});
  final String message;
  final NoticeTone tone;
  @override
  Widget build(BuildContext context) {
    final (background, ink, icon) = switch (tone) {
      NoticeTone.error => (
        AppColors.errorLight,
        AppColors.errorText,
        Icons.error_outline_rounded,
      ),
      NoticeTone.warning => (
        AppColors.warningLight,
        AppColors.warningText,
        Icons.warning_amber_rounded,
      ),
      NoticeTone.success => (
        AppColors.successLight,
        AppColors.successText,
        Icons.check_circle_outline_rounded,
      ),
      NoticeTone.info => (
        AppColors.muted,
        AppColors.ink,
        Icons.info_outline_rounded,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: AnimatedContainer(
          duration: AppMotion.duration(context),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: ink),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.caption.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.label, {
    required this.icon,
    this.color = AppColors.brandPrimary,
    super.key,
  });
  final String label;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppTypography.sectionTitle.copyWith(color: color),
            ),
          ),
        ],
      ),
    ),
  );
}

class StepProgress extends StatelessWidget {
  const StepProgress({required this.labels, required this.current, super.key});
  final List<String> labels;
  final int current;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked =
          constraints.maxWidth <
          (labels.length * 106) * MediaQuery.textScalerOf(context).scale(1);
      return Flex(
        direction: stacked ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: stacked
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          for (final (i, label) in labels.indexed)
            Flexible(
              flex: stacked ? 0 : 1,
              fit: stacked ? FlexFit.loose : FlexFit.tight,
              child: Semantics(
                selected: current == i,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.duration(context),
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= current
                            ? AppColors.brandPrimary
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      label,
                      style: AppTypography.label.copyWith(
                        fontWeight: current == i
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: current == i
                            ? AppColors.brandPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
