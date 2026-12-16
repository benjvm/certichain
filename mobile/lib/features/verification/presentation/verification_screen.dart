import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/certichain_logo.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/read_state.dart';
import '../domain/blockchain_verification.dart';
import '../domain/hash_comparison.dart';
import '../domain/verification_link.dart';
import '../domain/verification_repository.dart';
import 'blockchain_evidence_panel.dart';
import 'opening_check_panel.dart';
import 'public_query_cooldown.dart';
import 'public_revocation_panel.dart';
import 'qr_scanner_panel.dart';
import 'verification_controller.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({
    required this.repository,
    this.initialCode,
    this.cooldown,
    this.comparisonRepository,
    this.comparisonPicker,
    this.pdfHasher,
    this.verificationLink,
    this.scannerFactory,
    this.onHome,
    this.onCode,
    this.openingInput,
    super.key,
  });
  final VerificationRepository repository;
  final OpeningInput? openingInput;
  final PublicQueryCooldown? cooldown;
  final HashComparisonRepository? comparisonRepository;
  final ComparisonPdfPicker? comparisonPicker;
  final PdfHasher? pdfHasher;
  final VerificationLink? verificationLink;
  final ScannerSession Function()? scannerFactory;
  final String? initialCode;
  final VoidCallback? onHome;
  final ValueChanged<String?>? onCode;
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late final VerificationController _controller;
  late final TextEditingController _text;
  final _focus = FocusNode();
  bool _scanning = false;
  bool _openingCheck = false;
  @override
  void initState() {
    super.initState();
    _controller = VerificationController(
      widget.repository,
      comparisonRepository: widget.comparisonRepository,
      picker: widget.comparisonPicker,
      hasher: widget.pdfHasher,
      cooldown: widget.cooldown,
    );
    _text = TextEditingController(text: widget.initialCode ?? '');
    _controller.changeCode(_text.text);
    if (widget.initialCode != null) unawaited(_controller.submit());
  }

  @override
  void didUpdateWidget(VerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCode != widget.initialCode) {
      _scanning = false;
      _openingCheck = false;
      _text.text = widget.initialCode ?? '';
      _controller.changeCode(_text.text);
      if (widget.initialCode != null) unawaited(_controller.submit());
    }
  }

  void _submit() {
    if (!_controller.canSubmit) return;
    final code = normalizeCredentialCode(_text.text);
    if (code != null && widget.onCode != null && code != widget.initialCode) {
      widget.onCode!(code);
    } else {
      unawaited(_controller.submit());
    }
    if (code != null) {
      _text.text = code;
      _focus.unfocus();
    }
  }

  void _another() {
    _text.clear();
    _openingCheck = false;
    _controller.changeCode('');
    widget.onCode?.call(null);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _comparisonMessage() => switch (_controller.comparisonPhase) {
    ComparisonPhase.idle =>
      'Selecciona la copia que quieres comparar (máximo 8 MiB).',
    ComparisonPhase.selecting => 'Seleccionando archivo…',
    ComparisonPhase.hashing => 'Calculando SHA-256 en tu dispositivo…',
    ComparisonPhase.querying => 'Comparando con el registro…',
    ComparisonPhase.cancelled => 'Comparación cancelada.',
    ComparisonPhase.done => switch (_controller.integrity) {
      FileIntegrity.match =>
        'El PDF coincide byte a byte con el documento registrado.',
      FileIntegrity.integrityMismatch =>
        'El PDF no coincide con el documento registrado.',
      _ => 'No hay un documento registrado elegible para comparar.',
    },
    ComparisonPhase.error => switch (_controller.localPdfFailure) {
      LocalPdfFailure.empty => 'El archivo está vacío.',
      LocalPdfFailure.tooLarge =>
        'El archivo supera el límite de 8 MiB (8.388.608 bytes).',
      LocalPdfFailure.unreadable =>
        'No pudimos leer el archivo. Selecciónalo de nuevo.',
      null => switch (_controller.comparisonFailure) {
        VerificationFailure.rateLimited =>
          'Temporalmente no se admiten más consultas.',
        VerificationFailure.timeout || VerificationFailure.network =>
          'No pudimos conectar. Reintenta manualmente.',
        VerificationFailure.unavailable =>
          'La comparación está temporalmente no disponible.',
        _ => 'No pudimos interpretar la comparación. Reintenta más tarde.',
      },
    },
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => Scaffold(
      appBar: AppTopBar(
        title: 'Verificar certificado',
        onBack: widget.onHome,
        textScale: MediaQuery.textScalerOf(context).scale(1),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.scannerFactory != null &&
                      widget.verificationLink != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_scanning)
                          QrScannerPanel(
                            link: widget.verificationLink!,
                            createSession: widget.scannerFactory!,
                            onClose: () => setState(() => _scanning = false),
                            onCode: (code) {
                              setState(() => _scanning = false);
                              _text.text = code;
                              _controller.changeCode(code);
                              _submit();
                            },
                          )
                        else if (_controller.result == null &&
                            !_controller.loading)
                          _ScanEntry(
                            onPressed: () => setState(() => _scanning = true),
                          )
                        else
                          AppButton(
                            label: 'Escanear QR',
                            icon: AppIcons.scan,
                            style: AppButtonStyle.outline,
                            onPressed: () => setState(() => _scanning = true),
                          ),
                        const SizedBox(height: AppSpacing.xl),
                        if (_controller.result == null &&
                            !_controller.loading) ...[
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(child: Divider()),
                              Flexible(
                                flex: 5,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    'o introduce el código',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ],
                    ),
                  TextField(
                    controller: _text,
                    focusNode: _focus,
                    autocorrect: false,
                    enableSuggestions: false,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    onChanged: _controller.changeCode,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Código del certificado',
                      helperText: 'UUID de 36 caracteres con guiones.',
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                      errorText:
                          _controller.failure ==
                              VerificationFailure.invalidInput
                          ? 'Introduce un código UUID válido.'
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Verificar',
                    icon: Icons.search_rounded,
                    isLoading: _controller.loading,
                    onPressed: _controller.canSubmit ? _submit : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Consulta el registro de CertiChain. Esta comprobación no compara una copia del PDF ni acredita la identidad de quien lo presenta.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_controller.loading)
                    const ReadLoading(label: 'Consultando el registro'),
                  if (_controller.failure != null &&
                      _controller.failure != VerificationFailure.invalidInput)
                    Notice(switch (_controller.failure!) {
                      VerificationFailure.network ||
                      VerificationFailure.timeout =>
                        'No pudimos conectar. Reintenta manualmente.',
                      VerificationFailure.rateLimited =>
                        'Temporalmente no se admiten más consultas.',
                      VerificationFailure.unavailable =>
                        'La comprobación está temporalmente no disponible.',
                      _ => 'No pudimos interpretar la respuesta. Reintenta más tarde.',
                    }, tone: NoticeTone.error),
                  if (_controller.waitSeconds > 0)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Espera ${_controller.waitSeconds} segundos para volver a consultar.',
                      ),
                    ),
                  if (_controller.result case final result?) ...[
                    if (_controller.resultIsPrevious)
                      const Notice(
                        'Resultado anterior. La nueva comparación aún no ha confirmado el estado del certificado. La fecha corresponde a la consulta anterior.',
                        tone: NoticeTone.warning,
                      ),
                    _Result(
                      result: result,
                      previous: _controller.resultIsPrevious,
                    ),
                    if (result.revocation ?? _controller.previousRevocation
                        case final revocation?)
                      PublicRevocationPanel(
                        revocation: revocation,
                        previous:
                            _controller.resultIsPrevious ||
                            result.revocation == null,
                      )
                    else if (result.record != null)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.lg),
                        child: Text(
                          'Esta versión no incluye progreso ni evidencia de revocación. Su ausencia no demuestra que el certificado no esté revocado.',
                          style: AppTypography.caption,
                        ),
                      ),
                    if (result.blockchain ?? _controller.previousBlockchain
                        case final evidence?)
                      BlockchainEvidencePanel(
                        evidence: evidence,
                        previous:
                            _controller.resultIsPrevious ||
                            result.blockchain == null,
                      ),
                    if ((result.record != null ||
                            _controller.comparisonPhase !=
                                ComparisonPhase.idle) &&
                        widget.comparisonRepository != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      const Divider(),
                      const SectionHeading(
                        'Mi copia · Integridad del PDF',
                        icon: Icons.picture_as_pdf_outlined,
                      ),
                      const Text(
                        'El archivo permanece en tu dispositivo. Solo se envían el código y su SHA-256. Volver a guardar un PDF puede cambiar sus bytes y producir una discrepancia. Una coincidencia no cambia el estado del certificado.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Comparar mi PDF',
                        icon: Icons.difference_outlined,
                        style: AppButtonStyle.outline,
                        onPressed: _controller.canCompare
                            ? _controller.selectAndCompare
                            : null,
                      ),
                      Notice(
                        _comparisonMessage(),
                        tone: switch (_controller.comparisonPhase) {
                          ComparisonPhase.error => NoticeTone.error,
                          ComparisonPhase.done => switch (_controller
                              .integrity) {
                            FileIntegrity.match => NoticeTone.success,
                            FileIntegrity.integrityMismatch => NoticeTone.error,
                            _ => NoticeTone.warning,
                          },
                          _ => NoticeTone.info,
                        },
                      ),
                      if (_controller.comparisonPhase == ComparisonPhase.done &&
                          result.record != null)
                        Text(
                          'Comparación: ${result.record!.checkedAt.toUtc().toIso8601String()} · registro CertiChain (comparación candidata v1).',
                        ),
                      if (_controller.comparisonPhase ==
                              ComparisonPhase.error &&
                          _controller.comparisonFailure != null)
                        TextButton(
                          onPressed: _controller.canCompare
                              ? _controller.retryComparison
                              : null,
                          child: const Text('Reintentar comparación'),
                        ),
                      if ({
                        ComparisonPhase.selecting,
                        ComparisonPhase.hashing,
                        ComparisonPhase.querying,
                      }.contains(_controller.comparisonPhase))
                        TextButton(
                          onPressed: _controller.cancelComparison,
                          child: const Text('Cancelar comparación'),
                        ),
                    ],
                    if (result.record != null &&
                        widget.openingInput != null &&
                        widget.comparisonPicker != null &&
                        widget.pdfHasher != null) ...[
                      TextButton(
                        onPressed: _controller.loading
                            ? null
                            : () => setState(
                                () => _openingCheck = !_openingCheck,
                              ),
                        child: Text(
                          _openingCheck
                              ? 'Cerrar comprobación con apertura'
                              : 'Comprobar con apertura',
                        ),
                      ),
                      if (_openingCheck)
                        OpeningCheckPanel(
                          key: ValueKey((
                            result.record!.code,
                            result.blockchain,
                          )),
                          code: result.record!.code,
                          evidence: _controller.resultIsPrevious
                              ? null
                              : result.blockchain,
                          input: widget.openingInput!,
                          picker: widget.comparisonPicker!,
                          hasher: widget.pdfHasher!,
                        ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Actualizar comprobación',
                      style: AppButtonStyle.outline,
                      onPressed: _controller.canSubmit ? _submit : null,
                    ),
                  ],
                  if (_controller.result != null || _controller.failure != null)
                    TextButton(
                      onPressed: _another,
                      child: const Text('Consultar otro código'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.result, this.previous = false});
  final VerificationResult result;
  final bool previous;
  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (result.status) {
      VerificationStatus.valid => (
        'Registro encontrado y vigente',
        Icons.check_circle_outline,
        AppColors.successText,
      ),
      VerificationStatus.revoked => (
        'Certificado revocado',
        Icons.cancel_outlined,
        AppColors.errorText,
      ),
      VerificationStatus.expired => (
        'Certificado caducado',
        Icons.schedule,
        AppColors.warningText,
      ),
      VerificationStatus.issuerUnavailable => (
        'Emisor sin aprobación vigente',
        Icons.info_outline,
        AppColors.warningText,
      ),
      VerificationStatus.notFound => (
        'No encontramos un registro verificable con este código',
        Icons.search_off,
        AppColors.textSecondary,
      ),
    };
    final record = result.record;
    return Semantics(
      liveRegion: true,
      child: Reveal(
        key: ValueKey(result),
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: color.withValues(alpha: .09),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Icon(icon, color: color, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Registro CertiChain',
                              style: AppTypography.label.copyWith(color: color),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: AppTypography.sectionTitle.copyWith(
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (record != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Text(record.title, style: AppTypography.credential),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Emisor: ${record.issuer}',
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Text('Emitido: ${_date(record.issuedAt)}'),
                      Text(
                        record.expiresAt == null
                            ? 'Sin fecha de expiración'
                            : 'Expira: ${_date(record.expiresAt!)}',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'Código del certificado',
                        style: AppTypography.label,
                      ),
                      const SizedBox(height: 4),
                      SelectableText(record.code),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${previous ? 'Consulta anterior' : 'Comprobado'}: ${_date(record.checkedAt)}',
                      ),
                      const Text(
                        'Todas las fechas se muestran en UTC.',
                        style: AppTypography.caption,
                      ),
                      const Text(
                        'Origen: registro CertiChain.',
                        style: AppTypography.caption,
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

  String _date(DateTime value) {
    final d = value.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}:${two(d.second)} UTC';
  }
}

class _ScanEntry extends StatelessWidget {
  const _ScanEntry({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: AppColors.brandPrimaryDark,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: CustomPaint(
        painter: const Engraving(),
        child: InkWell(
          onTap: onPressed,
          highlightColor: Colors.white12,
          splashColor: Colors.white12,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.scan, color: AppColors.mint, size: 62),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Escanear QR',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.surface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.mint,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
