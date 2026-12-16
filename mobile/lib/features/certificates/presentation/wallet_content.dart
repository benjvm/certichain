import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/certichain_logo.dart';
import '../../../core/widgets/read_state.dart';
import '../domain/certificate_repository.dart';
import 'certificate_card.dart';

class WalletContent extends StatelessWidget {
  const WalletContent({
    required this.future,
    required this.onRetry,
    required this.now,
    required this.onOpenCertificate,
    this.recent = false,
    this.onOpenWallet,
    this.homeActions,
    super.key,
  });
  final Future<CertificateWallet> future;
  final VoidCallback onRetry;
  final DateTime now;
  final bool recent;
  final VoidCallback? onOpenWallet;
  final ValueChanged<String> onOpenCertificate;
  final Widget? homeActions;
  @override
  Widget build(BuildContext context) => FutureBuilder<CertificateWallet>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ReadLoading(label: 'Cargando certificados'),
            const SizedBox(height: AppSpacing.section),
            ?homeActions,
          ],
        );
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReadError(
              message: 'No pudimos cargar tus certificados.',
              onRetry: onRetry,
            ),
            const SizedBox(height: AppSpacing.section),
            ?homeActions,
          ],
        );
      }
      final wallet = snapshot.requireData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (recent) ...[
            Material(
              color: AppColors.brandPrimaryLight,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: InkWell(
                onTap: onOpenWallet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 20,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${wallet.total}',
                              style: AppTypography.h2.copyWith(
                                fontSize: 38,
                                height: 1.13,
                                color: AppColors.brandPrimaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Certificados en tu wallet',
                              style: AppTypography.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (MediaQuery.textScalerOf(context).scale(1) < 1.5)
                        const Seal(size: 68, color: AppColors.brandPrimary),
                      const SizedBox(width: 8),
                      const Icon(
                        AppIcons.forward,
                        color: AppColors.brandPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text(
                  'Certificados recientes',
                  style: AppTypography.sectionTitle,
                ),
                TextButton(
                  onPressed: onOpenWallet,
                  child: const Text('Ver todos'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ] else ...[
            Semantics(
              selected: true,
              header: true,
              child: const Text('Todos', style: AppTypography.sectionTitle),
            ),
            const SizedBox(height: 4),
            Text(
              wallet.total == 1
                  ? '1 certificado · por fecha de emisión'
                  : '${wallet.total} certificados · ordenados por fecha de emisión',
              style: AppTypography.caption,
            ),
            if (wallet.total > wallet.certificates.length)
              const Text('Se muestran los 50 más recientes.'),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (wallet.certificates.isEmpty)
            const ReadEmpty(
              title: 'Aún no tienes certificados',
              message: 'Cuando una institución te emita un certificado, aparecerá aquí.',
            )
          else
            LayoutBuilder(
              builder: (context, box) {
                final split =
                    box.maxWidth >= 620 &&
                    MediaQuery.textScalerOf(context).scale(1) <= 1.1 &&
                    !recent;
                return Wrap(
                  spacing: AppSpacing.lg,
                  children: [
                    for (final certificate in wallet.certificates.take(
                      recent ? 3 : CertificateRepository.walletLimit,
                    ))
                      SizedBox(
                        width: split
                            ? (box.maxWidth - AppSpacing.lg) / 2
                            : box.maxWidth,
                        child: CertificateCard(
                          certificate: certificate,
                          now: now,
                          onOpen: () => onOpenCertificate(certificate.id),
                        ),
                      ),
                  ],
                );
              },
            ),
          Text(
            'El estado indica vigencia y revocación. No acredita verificación en blockchain.',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (!recent) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Consulta la disponibilidad del PDF y el QR en el detalle.',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (homeActions != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            homeActions!,
          ],
        ],
      );
    },
  );
}
