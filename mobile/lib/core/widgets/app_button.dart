import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

enum AppButtonStyle { primary, outline, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.style = AppButtonStyle.primary,
    this.icon,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonStyle style;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final primary = style == AppButtonStyle.primary;
    final outline = style == AppButtonStyle.outline;
    final foreground = primary && (enabled || isLoading)
        ? AppColors.surface
        : enabled || isLoading
        ? AppColors.brandPrimary
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      enabled: enabled,
      label: isLoading ? '$label. En curso' : label,
      liveRegion: isLoading,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          style: ButtonStyle(
            animationDuration: AppMotion.duration(context),
            minimumSize: const WidgetStatePropertyAll(
              Size(48, AppSizes.button),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            side: outline
                ? const WidgetStatePropertyAll(
                    BorderSide(color: AppColors.fieldBorder),
                  )
                : null,
            foregroundColor: WidgetStatePropertyAll(foreground),
            overlayColor: WidgetStatePropertyAll(
              primary ? Colors.white12 : AppColors.brandPrimaryLight,
            ),
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (!primary) {
                return outline ? AppColors.surface : Colors.transparent;
              }
              if (!enabled && !isLoading) return AppColors.muted;
              if (states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.focused)) {
                return AppColors.brandPrimaryDark;
              }
              return AppColors.brandPrimary;
            }),
            textStyle: const WidgetStatePropertyAll(AppTypography.button),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: isLoading ? 0 : 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: foreground),
                      const SizedBox(width: 10),
                    ],
                    Flexible(child: Text(label, textAlign: TextAlign.center)),
                  ],
                ),
              ),
              if (isLoading)
                SizedBox.square(
                  dimension: 20,
                  child: AppMotion.reduced(context)
                      ? Icon(
                          Icons.hourglass_top_rounded,
                          color: foreground,
                          size: 20,
                        )
                      : CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: foreground,
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
