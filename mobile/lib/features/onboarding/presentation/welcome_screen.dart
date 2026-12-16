import 'package:flutter/material.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/certichain_logo.dart';
import 'widgets/welcome_illustration.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onStart, this.onVerify});
  final VoidCallback? onStart;
  final VoidCallback? onVerify;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide =
              box.maxWidth >= 840 &&
              MediaQuery.textScalerOf(context).scale(1) < 1.5;
          final compact = box.maxHeight < 680;
          final brand = Row(
            children: [
              const Expanded(child: BrandSignature()),
              const SizedBox(width: 12),
              Semantics(
                label: 'Página 1 de 3',
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        width: i == 0 ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == 0
                              ? AppColors.brandPrimary
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
          final artwork = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide
                    ? 435
                    : compact
                    ? 230
                    : 360,
              ),
              child: const Reveal(child: WelcomeIllustration()),
            ),
          );
          final actions = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Certificados digitales,\nverificables y seguros',
                  style: AppTypography.display.copyWith(
                    fontSize: wide
                        ? 36
                        : box.maxWidth < 370
                        ? 26
                        : 31,
                  ),
                ),
              ),
              SizedBox(height: compact ? 24 : 40),
              AppButton(
                label: 'Comenzar',
                icon: Icons.arrow_forward_rounded,
                onPressed: onStart ?? () => _startNextPhase(context),
              ),
              if (onVerify != null) ...[
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: onVerify,
                  icon: const Icon(AppIcons.scan, size: 20),
                  label: const Text(
                    'Verificar certificado',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          );
          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: box.maxHeight,
                  maxWidth: wide ? 1060 : 470,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 40 : 24,
                    vertical: compact ? 16 : 32,
                  ),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(child: artwork),
                            const SizedBox(width: 72),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  brand,
                                  const SizedBox(height: 64),
                                  actions,
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            brand,
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: artwork,
                            ),
                            actions,
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  void _startNextPhase(BuildContext context) {
    Navigator.of(context).pushNamed(AppRouter.loginRoute);
  }
}
