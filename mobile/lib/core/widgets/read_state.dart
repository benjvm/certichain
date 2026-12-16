import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_icons.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'feedback.dart';

class ReadError extends StatelessWidget {
  const ReadError({required this.message, required this.onRetry, super.key});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Notice(message, tone: NoticeTone.error),
      TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(AppIcons.refresh, size: 20),
        label: const Text('Reintentar'),
      ),
    ],
  );
}

class ReadLoading extends StatelessWidget {
  const ReadLoading({required this.label, super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: label,
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.md),
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final width in const [1.0, .62])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FractionallySizedBox(
                        widthFactor: width,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.muted,
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppRadius.xs),
                            ),
                          ),
                          child: SizedBox(height: 10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ReadEmpty extends StatelessWidget {
  const ReadEmpty({
    required this.title,
    required this.message,
    this.icon = AppIcons.document,
    super.key,
  });
  final String title;
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.section,
    ),
    child: Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.brandPrimaryLight,
          child: Icon(icon, color: AppColors.brandPrimary, size: 28),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}
