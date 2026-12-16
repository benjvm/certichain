import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/certichain_logo.dart';
import '../../../core/widgets/read_state.dart';
import '../domain/profile_repository.dart';

class ProfileContent extends StatelessWidget {
  const ProfileContent({
    required this.future,
    required this.onRetry,
    this.greeting = false,
    super.key,
  });
  final Future<UserProfile?> future;
  final VoidCallback onRetry;
  final bool greeting;
  @override
  Widget build(BuildContext context) => FutureBuilder<UserProfile?>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const ReadLoading(label: 'Cargando perfil');
      }
      if (snapshot.hasError) {
        return ReadError(
          message: 'No pudimos cargar tu perfil.',
          onRetry: onRetry,
        );
      }
      final profile = snapshot.data;
      if (profile == null) {
        return ReadError(
          message: 'Tu perfil no está disponible. Reintenta o cierra sesión. Si el problema continúa, contacta con soporte.',
          onRetry: onRetry,
        );
      }
      final role = Text(switch (profile.role) {
        'holder' => 'Estudiante',
        'institution_admin' => 'Administrador institucional',
        'platform_admin' => 'Administrador de plataforma',
        _ => 'Cuenta autenticada',
      }, style: AppTypography.caption);
      if (greeting) {
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Hola, ${profile.fullName}',
                      style: AppTypography.greeting,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  role,
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _avatar(),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Seal(size: 108, color: AppColors.brandPrimary),
                _avatar(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              profile.fullName,
              textAlign: TextAlign.center,
              style: AppTypography.greeting,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(child: role),
          const SizedBox(height: AppSpacing.section),
          if (profile.role == 'holder') ...[
            const Text('ID de titular', style: AppTypography.sectionTitle),
            const SizedBox(height: 8),
            const Text(
              'Comparte voluntariamente tu ID con la institución que vaya a emitir tu certificado. No es tu correo electrónico ni concede acceso a tu cuenta.',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              icon: AppIcons.copy,
              label: 'Copiar mi ID de titular',
              onPressed: () async {
                try {
                  await Clipboard.setData(ClipboardData(text: profile.id));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ID de titular copiado')),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No pudimos copiar el ID.')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: AppSpacing.section),
          ],
          const Text('Mi cuenta', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          for (final option in const [
            (AppIcons.profile, 'Información personal', 'Edición no disponible'),
            (AppIcons.security, 'Seguridad', 'No disponible'),
            (AppIcons.notification, 'Notificaciones', 'No disponible'),
            (AppIcons.settings, 'Configuración', 'No disponible'),
          ]) ...[
            const Divider(),
            Semantics(
              enabled: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(option.$1, size: 22, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(option.$2, style: AppTypography.bodyMedium),
                          Text(option.$3, style: AppTypography.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
      );
    },
  );
  Widget _avatar() => Semantics(
    label: 'Avatar genérico',
    image: true,
    child: Container(
      width: greeting ? AppSizes.avatar : AppSizes.profileAvatar,
      height: greeting ? AppSizes.avatar : AppSizes.profileAvatar,
      decoration: const BoxDecoration(
        color: AppColors.brandPrimaryDark,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        AppIcons.profile,
        color: AppColors.mint,
        size: AppSizes.iconLarge,
      ),
    ),
  );
}
