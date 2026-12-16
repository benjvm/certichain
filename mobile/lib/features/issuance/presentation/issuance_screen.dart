import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/certichain_logo.dart';
import '../../../core/widgets/feedback.dart';
import '../../institutions/domain/institution_repository.dart';
import '../../institutions/presentation/membership_label.dart';
import '../domain/issuance_repository.dart';
import 'issuance_controller.dart';

class IssuanceScreen extends StatefulWidget {
  const IssuanceScreen({
    required this.userId,
    required this.institution,
    required this.institutions,
    required this.repository,
    required this.picker,
    required this.store,
    required this.onSessionExpired,
    this.sessionChanges,
    this.clock,
    this.onConfirmed,
    super.key,
  });
  final String userId;
  final InstitutionMembership institution;
  final InstitutionRepository institutions;
  final IssuanceRepository repository;
  final PdfPicker picker;
  final PendingAttemptStore store;
  final VoidCallback onSessionExpired;
  final Listenable? sessionChanges;
  final DateTime Function()? clock;
  final VoidCallback? onConfirmed;
  @override
  State<IssuanceScreen> createState() => _IssuanceScreenState();
}

class _IssuanceScreenState extends State<IssuanceScreen>
    with WidgetsBindingObserver {
  late final IssuanceController _controller;
  final _form = GlobalKey<FormState>();
  final _holder = TextEditingController(),
      _title = TextEditingController(),
      _description = TextEditingController();
  IssuanceData? _data;
  SelectedPdf? _pdf;
  DateTime? _expires;
  InstitutionMembership? _membership;
  int _step = 0, _generation = 0;
  bool _checking = true, _picking = false;
  String? _localError;
  Timer? _timer;
  bool _announced = false;
  @override
  void initState() {
    super.initState();
    _controller = IssuanceController(
      userId: widget.userId,
      institutionId: widget.institution.id,
      repository: widget.repository,
      store: widget.store,
      clock: widget.clock,
    )..addListener(_changed);
    unawaited(_controller.restore());
    WidgetsBinding.instance.addObserver(this);
    widget.sessionChanges?.addListener(_refresh);
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_controller.retryAt != null && mounted) setState(() {});
      if (timer.tick % 30 == 0) _refresh();
    });
  }

  void _changed() {
    if (!mounted) return;
    if (_controller.failure?.code == 'unauthenticated') {
      widget.onSessionExpired();
      return;
    }
    if (_controller.certificateId != null && !_announced) {
      _announced = true;
      widget.onConfirmed?.call();
    }
    if (_controller.failure?.code == 'forbidden') _refresh();
    setState(() {});
  }

  Future<void> _refresh() async {
    final generation = ++_generation;
    if (mounted) setState(() => _checking = true);
    try {
      final members = await widget.institutions.readMemberships(widget.userId);
      if (!mounted || generation != _generation) return;
      final matches = members.where((m) => m.id == widget.institution.id);
      setState(() {
        _membership = matches.isEmpty ? null : matches.first;
        _checking = false;
        _localError = null;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() {
          _checking = false;
          _membership = null;
          _localError =
              'No pudimos comprobar tus permisos. Actualiza antes de emitir.';
        });
      }
    }
  }

  Future<void> _pick() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _localError = null;
    });
    try {
      final pdf = await widget.picker.pick();
      if (mounted && pdf != null) setState(() => _pdf = pdf);
    } catch (error) {
      if (mounted) {
        setState(
          () => _localError = error is IssuanceException
              ? error.message
              : 'No pudimos leer el archivo. Selecciónalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _date() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _expires ?? now.add(const Duration(days: 1)),
      firstDate: _controller.pending == null
          ? DateTime(now.year, now.month, now.day + 1)
          : DateTime(2000),
      lastDate: DateTime(now.year + 10, now.month, now.day),
    );
    if (mounted && date != null) {
      setState(() => _expires = DateTime.utc(date.year, date.month, date.day));
    }
  }

  void _next() {
    if (_step == 0) {
      if (!_form.currentState!.validate()) return;
      try {
        _data = IssuanceData(
          holderId: _holder.text,
          title: _title.text,
          description: _description.text,
          expiresAt: _expires,
          reconstructing: _controller.pending != null,
        );
      } catch (error) {
        setState(() => _localError = (error as IssuanceException).message);
        return;
      }
    }
    if (_step == 1 && _pdf == null) {
      setState(() => _localError = 'Selecciona un PDF antes de confirmar.');
      return;
    }
    setState(() {
      _step++;
      _localError = null;
    });
  }

  Future<void> _submit() async {
    if (_controller.busy || _checking || !_controller.ready) return;
    await _refresh();
    if (!mounted || _membership?.canIssue != true) return;
    await _controller.submit(_data!, _pdf!);
  }

  Future<void> _newAttempt() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: AppColors.warningText,
        ),
        title: const Text('Iniciar una emisión nueva'),
        content: const Text(
          'Una clave nueva puede crear un duplicado si la operación anterior se completó. Revisa primero Certificados emitidos y, ante conflicto o intento fallido, consulta con administración. Esta acción abandona el recibo anterior y no cancela el backend.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Conservar intento'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iniciar emisión nueva'),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) {
      try {
        await _controller.startNewDeliberately();
        if (mounted) setState(() => _step = 0);
      } catch (_) {
        if (mounted) {
          setState(
            () => _localError = 'No pudimos retirar el recibo. Reintenta.',
          );
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    widget.picker.cancel();
    _timer?.cancel();
    _generation++;
    widget.sessionChanges?.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _holder.dispose();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = _controller.request != null;
    final allowed = !_checking && _membership?.canIssue == true;
    return PopScope(
      canPop: !_controller.busy,
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Emitir certificado',
          onBack: _controller.busy ? null : () => Navigator.pop(context, false),
          onRefresh: _refresh,
          textScale: MediaQuery.textScalerOf(context).scale(1),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.formWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_controller.certificateId case final id?) ...[
                      const SizedBox(height: 32),
                      const Reveal(
                        child: Center(
                          child: Seal(size: 102, color: AppColors.brandPrimary),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          'Certificado emitido',
                          style: AppTypography.h1,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'El certificado ya está disponible en la wallet de su titular.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'ID del certificado',
                        style: AppTypography.label,
                      ),
                      const SizedBox(height: 6),
                      SelectableText(id),
                      const SizedBox(height: 32),
                      AppButton(
                        label: 'Ir a Certificados emitidos',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ] else ...[
                      Text(
                        _membership?.name ?? widget.institution.name,
                        style: AppTypography.credential,
                      ),
                      Text(
                        _membership == null
                            ? 'Membresía no disponible'
                            : _membership!.displayLabel,
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (_checking)
                        const Text('Comprobando membresía actual…'),
                      if (!allowed && !_checking)
                        Notice(
                          _localError ?? _membership?.blockReason ?? 'Ya no perteneces a esta institución. No puedes emitir.',
                          tone: NoticeTone.error,
                        ),
                      if (_controller.pending != null && !locked) ...[
                        const Notice(
                          'Hay un intento pendiente de esta cuenta e institución. Introduce exactamente sus datos y selecciona otra vez el PDF original. Solo se reutilizará su clave si la huella coincide. El recibo se conserva 7 días; después revisa el listado antes de emitir para evitar duplicados.',
                          tone: NoticeTone.warning,
                        ),
                        SelectableText('Clave: ${_controller.pending!.key}'),
                      ],
                      if (allowed) ...[
                        StepProgress(
                          current: _step,
                          labels: const [
                            '1 · Datos',
                            '2 · Documento',
                            '3 · Confirmar',
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        if (_step == 0)
                          Form(
                            key: _form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  key: const Key('holder-id'),
                                  controller: _holder,
                                  decoration: const InputDecoration(
                                    labelText: 'ID del titular',
                                    prefixIcon: Icon(
                                      AppIcons.profile,
                                      size: 20,
                                    ),
                                    errorMaxLines: 4,
                                    helperText: 'UUID compartido voluntariamente por el estudiante desde Mi perfil.',
                                    helperMaxLines: 10,
                                  ),
                                  validator: (value) =>
                                      isUuid((value ?? '').trim()) ? null : 'Introduce un ID de titular UUID válido.',
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    alignment: Alignment.centerLeft,
                                  ),
                                  icon: const Icon(
                                    Icons.content_paste_rounded,
                                    size: 19,
                                  ),
                                  onPressed: () async {
                                    try {
                                      final value = await Clipboard.getData(
                                        Clipboard.kTextPlain,
                                      );
                                      if (mounted && value?.text != null) {
                                        _holder.text = value!.text!.trim();
                                      }
                                    } catch (_) {
                                      if (mounted) {
                                        setState(
                                          () => _localError = 'No pudimos pegar. Introduce el ID manualmente.',
                                        );
                                      }
                                    }
                                  },
                                  label: const Text('Pegar ID del titular'),
                                ),
                                TextFormField(
                                  key: const Key('issuance-title'),
                                  controller: _title,
                                  decoration: const InputDecoration(
                                    labelText: 'Título',
                                    helperText: '1–200 caracteres',
                                  ),
                                  validator: (value) =>
                                      IssuanceData.titleError(value ?? ''),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                TextFormField(
                                  key: const Key('issuance-description'),
                                  controller: _description,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    labelText: 'Descripción (opcional)',
                                    alignLabelWithHint: true,
                                    helperText: 'Hasta 4000 caracteres, sin saltos de línea ni controles.',
                                    helperMaxLines: 8,
                                  ),
                                  validator: IssuanceData.descriptionError,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  _expires == null
                                      ? 'Sin fecha de expiración'
                                      : 'Expiración (00:00 UTC): ${_expires!.toIso8601String().substring(0, 10)}',
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    alignment: Alignment.centerLeft,
                                  ),
                                  icon: const Icon(AppIcons.calendar, size: 19),
                                  onPressed: _date,
                                  label: const Text(
                                    'Elegir expiración (opcional)',
                                  ),
                                ),
                                if (_expires != null)
                                  TextButton(
                                    onPressed: () =>
                                        setState(() => _expires = null),
                                    child: const Text('Quitar expiración'),
                                  ),
                              ],
                            ),
                          ),
                        if (_step == 1) ...[
                          const SizedBox(height: 16),
                          const Center(
                            child: CircleAvatar(
                              radius: 38,
                              backgroundColor: AppColors.brandPrimaryLight,
                              child: Icon(
                                Icons.picture_as_pdf_outlined,
                                size: 36,
                                color: AppColors.brandPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Documento original',
                            style: AppTypography.sectionTitle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Un PDF .pdf, máximo 8 MiB. El servidor valida el contenido real y la compatibilidad del documento.',
                            style: AppTypography.caption,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          if (_pdf != null)
                            Notice(
                              '${_pdf!.name}\n${_pdf!.bytes.length} bytes',
                            ),
                          AppButton(
                            icon: Icons.upload_file_rounded,
                            label: _pdf == null
                                ? 'Seleccionar PDF'
                                : 'Reemplazar PDF',
                            onPressed: _pick,
                            isLoading: _picking,
                            style: AppButtonStyle.outline,
                          ),
                        ],
                        if (_step == 2) ...[
                          const Text(
                            'Revisa antes de emitir',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _summary('Institución', _membership!.name),
                          _summary('ID del titular', _data!.holderId),
                          _summary('Título', _data!.title),
                          _summary(
                            'Descripción',
                            _data!.description ?? 'Sin descripción',
                          ),
                          _summary(
                            'Expiración (UTC)',
                            _data!.expiresAt ?? 'Sin expiración',
                          ),
                          _summary(
                            'PDF',
                            '${_pdf!.name} · ${_pdf!.bytes.length} bytes',
                          ),
                          const SizedBox(height: 16),
                          if (_controller.busy)
                            const Notice(
                              'Esperando la confirmación del servidor. No cierres la pantalla. La petición no comunica un porcentaje de progreso.',
                            ),
                          if (_controller.failure case final failure?)
                            Notice(failure.message, tone: NoticeTone.error),
                          if (_controller.retryAt != null &&
                              !_controller.canRetry &&
                              _controller.failure?.recoverable == true)
                            Text(
                              'Podrás reintentar en ${_controller.retryAt!.difference(_controller.now).inSeconds.clamp(0, 86400)} segundos.',
                            ),
                          AppButton(
                            icon: locked ? AppIcons.refresh : AppIcons.award,
                            label: locked && !_controller.busy
                                ? 'Reintentar'
                                : 'Emitir certificado',
                            onPressed:
                                !_controller.ready ||
                                    _controller.failure != null &&
                                        locked &&
                                        !_controller.canRetry
                                ? null
                                : _submit,
                            isLoading: _controller.busy,
                          ),
                        ],
                        if (_step < 2) ...[
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                            label: 'Siguiente',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _next,
                          ),
                        ],
                        if (_step > 0 && !locked)
                          TextButton(
                            onPressed: () => setState(() => _step--),
                            child: const Text('Anterior'),
                          ),
                      ],
                      if (_localError != null && allowed)
                        Notice(_localError!, tone: NoticeTone.error),
                      if ((_controller.pending != null || locked) &&
                          !_controller.busy)
                        TextButton(
                          onPressed: _newAttempt,
                          child: const Text(
                            'Revisé la operación · Iniciar una emisión nueva',
                          ),
                        ),
                      if (!_controller.ready)
                        TextButton(
                          onPressed: _controller.restore,
                          child: const Text('Cargar recibo de recuperación'),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 4),
        SelectableText(value),
      ],
    ),
  );
}
