import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/certichain_logo.dart';
import '../domain/certificate_repository.dart';
import 'status_badge.dart';

String certificateDate(DateTime value) {
  final date = value.toLocal();
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class CertificateCard extends StatelessWidget {
  const CertificateCard({
    required this.certificate,
    required this.now,
    required this.onOpen,
    super.key,
  });
  final Certificate certificate;
  final DateTime now;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Reveal(
      child: Semantics(
        button: true,
        hint: 'Abrir detalle del certificado',
        child: CredentialFace(
          certificate: certificate,
          now: now,
          onOpen: onOpen,
        ),
      ),
    ),
  );
}

/// The same printed face is used in the wallet and in the fresh detail read.
class CredentialFace extends StatelessWidget {
  const CredentialFace({
    required this.certificate,
    required this.now,
    this.onOpen,
    super.key,
  });
  final Certificate certificate;
  final DateTime now;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final validity = certificate.validityAt(now);
    final (paper, line, foil) = switch (validity) {
      CertificateValidity.valid => (
        AppColors.brandPrimaryDark,
        const Color(0x4470C3A6),
        AppColors.foil,
      ),
      CertificateValidity.expired => (
        const Color(0xFF293C51),
        const Color(0x405894C9),
        const Color(0xFFBFD5F0),
      ),
      CertificateValidity.revoked => (
        const Color(0xFF532D39),
        const Color(0x40CC788F),
        const Color(0xFFF1B6BE),
      ),
    };
    final detail = onOpen == null;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final dateStyle = AppTypography.caption.copyWith(color: AppColors.surface);
    final face = Padding(
      padding: EdgeInsets.all(narrow ? 14 : (detail ? 22 : 18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusBadge(validity: validity, compact: true),
                ),
              ),
              const SizedBox(width: 8),
              Seal(size: detail ? 54 : 42, color: foil),
            ],
          ),
          SizedBox(height: detail ? 24 : 12),
          Semantics(
            header: detail,
            child: Text(
              certificate.title,
              style: AppTypography.credential.copyWith(
                color: AppColors.surface,
                fontSize: narrow ? 21 : (detail ? 27 : 23),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            certificate.institutionName ?? 'Institución no disponible',
            style: AppTypography.bodyMedium.copyWith(color: foil),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(color: Color(0x44FFFFFF)),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Emitido: ${certificateDate(certificate.issuedAt)}',
                      style: dateStyle,
                    ),
                    if (certificate.expiresAt case final expiry?)
                      Text(
                        'Expira: ${certificateDate(expiry)}',
                        style: dateStyle,
                      )
                    else if (detail)
                      Text('Sin fecha de expiración', style: dateStyle),
                  ],
                ),
              ),
              if (!detail)
                const Icon(
                  AppIcons.forward,
                  color: AppColors.surface,
                  size: 20,
                ),
            ],
          ),
        ],
      ),
    );
    return Material(
      color: paper,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: CustomPaint(
        painter: Engraving(color: line),
        child: detail
            ? face
            : InkWell(
                onTap: onOpen,
                highlightColor: Colors.white12,
                splashColor: Colors.white24,
                child: face,
              ),
      ),
    );
  }
}
