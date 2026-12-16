import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/theme/app_colors.dart';
import 'package:mobile/app/theme/app_motion.dart';
import 'package:mobile/app/theme/app_theme.dart';
import 'package:mobile/core/widgets/app_bottom_navigation.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/feedback.dart';
import 'package:mobile/features/auth/presentation/login_screen.dart';
import 'package:mobile/features/auth/presentation/register_screen.dart';
import 'package:mobile/features/certificates/domain/certificate_repository.dart';
import 'package:mobile/features/certificates/presentation/certificate_card.dart';
import 'package:mobile/features/institutions/domain/institution_repository.dart';
import 'package:mobile/features/institutions/presentation/membership_label.dart';
import 'package:mobile/features/onboarding/presentation/welcome_screen.dart';

import 'fake_auth_repository.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    }
    await inter.load();
    await (FontLoader(
      'Lora',
    )..addFont(rootBundle.load('assets/fonts/Lora.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  test('institutional role labels preserve the role and actual status', () {
    for (final (role, label) in [
      (InstitutionalRole.owner, 'Propietario'),
      (InstitutionalRole.admin, 'Administrador'),
      (InstitutionalRole.issuer, 'Emisor'),
    ]) {
      for (final status in InstitutionStatus.values) {
        final membership = InstitutionMembership(
          id: 'institution',
          name: 'Institución',
          role: role,
          status: status,
        );
        expect(membership.displayLabel, '$label · ${membership.statusLabel}');
      }
    }
  });

  test('body text, buttons and state labels meet 4.5:1 contrast', () {
    for (final (ink, paper) in [
      (AppColors.textSecondary, AppColors.background),
      (AppColors.textSecondary, AppColors.muted),
      (AppColors.surface, AppColors.brandPrimary),
      (AppColors.foil, AppColors.brandPrimaryDark),
      (AppColors.successText, AppColors.successLight),
      (AppColors.warningText, AppColors.warningLight),
      (AppColors.errorText, AppColors.errorLight),
    ]) {
      final values = [ink.computeLuminance(), paper.computeLuminance()]..sort();
      expect(
        (values.last + .05) / (values.first + .05),
        greaterThanOrEqualTo(4.5),
        reason: '$ink on $paper',
      );
    }
  });

  testWidgets(
    'onboarding has labelled targets, readable text and safe margins',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.view.padding = const FakeViewPadding(top: 48, bottom: 24);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: WelcomeScreen(onStart: () {}, onVerify: () {}),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.text('CertiChain')).dy,
        greaterThanOrEqualTo(48),
      );
      expect(
        t.getBottomLeft(find.text('Verificar certificado')).dy,
        lessThanOrEqualTo(820),
      );
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(568, 320),
    const Size(1024, 680),
  ]) {
    testWidgets('auth actions remain reachable at 200% in $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      final auth = FakeAuthRepository();
      addTearDown(auth.events.close);
      for (final page in [
        const WelcomeScreen(),
        LoginScreen(repository: auth),
        RegisterScreen(repository: auth),
      ]) {
        await t.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2),
                disableAnimations: true,
              ),
              child: child!,
            ),
            home: page,
          ),
        );
        await t.pumpAndSettle();
        await t.ensureVisible(find.byType(AppButton));
        expect(find.byType(AppButton).hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets(
    'reduced motion presents the current credential immediately with its labelled validity',
    (t) async {
      var opened = 0;
      for (final (status, label) in [
        (CertificateStatus.active, 'Válido'),
        (CertificateStatus.revoked, 'Revocado'),
      ]) {
        await t.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: CertificateCard(
                  certificate: Certificate(
                    id: 'test',
                    holderId: 'holder',
                    institutionId: 'institution',
                    title: 'Curso de diseño',
                    issuedAt: DateTime(2025),
                    status: status,
                  ),
                  now: DateTime(2026),
                  onOpen: () => opened++,
                ),
                bottomNavigationBar: AppBottomNavigation(
                  selectedIndex: 1,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        );
        expect(
          find.bySemanticsLabel(RegExp('Vigencia: $label')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(Reveal),
            matching: find.byType(TweenAnimationBuilder<double>),
          ),
          findsNothing,
        );
        expect(find.text(label), findsOneWidget);
        await t.tap(find.text('Curso de diseño'));
        await t.pumpAndSettle();
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      }
      expect(opened, 2);
      expect(find.text('Válido'), findsNothing);
    },
  );

  testWidgets(
    'step selection and busy action are explicit with screen reader and reduced motion',
    (t) async {
      var calls = 0;
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: [
                  const StepProgress(
                    labels: ['1 · Datos', '2 · Documento', '3 · Confirmar'],
                    current: 1,
                  ),
                  AppButton(
                    label: 'Emitir certificado',
                    isLoading: true,
                    onPressed: () => calls++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        t.getSemantics(find.text('2 · Documento')),
        matchesSemantics(
          label: '2 · Documento',
          isSelected: true,
          hasSelectedState: true,
        ),
      );
      expect(
        find.bySemanticsLabel('Emitir certificado. En curso'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await t.tap(find.byType(AppButton));
      await t.pump();
      expect(calls, 0);
    },
  );
}
