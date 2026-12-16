import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_icons.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.contentWidth),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, destination) in const [
                  (AppIcons.home, Icons.home_rounded, 'Inicio'),
                  (
                    AppIcons.certificate,
                    Icons.account_balance_wallet_rounded,
                    'Certificados',
                  ),
                  (AppIcons.profile, Icons.person_rounded, 'Perfil'),
                ].indexed)
                  Expanded(
                    flex:
                        index == 1 &&
                            MediaQuery.textScalerOf(context).scale(1) > 1
                        ? 2
                        : 1,
                    child: _tab(context, index, destination),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _tab(
    BuildContext context,
    int index,
    (IconData, IconData, String) item,
  ) {
    final active = index == selectedIndex;
    final color = active ? AppColors.brandPrimary : AppColors.textSecondary;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: () => onSelected(index),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.bottomNavigation,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppMotion.duration(context),
                curve: Curves.easeOutCubic,
                height: 3,
                width: active ? 38 : 0,
                decoration: const BoxDecoration(
                  color: AppColors.brandPrimary,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Icon(active ? item.$2 : item.$1, size: 24, color: color),
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.$3,
                textAlign: TextAlign.center,
                style: AppTypography.navigation.copyWith(
                  color: color,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
