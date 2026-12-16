import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_icons.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/read_state.dart';
import '../../certificates/domain/certificate_document_repository.dart';
import '../../certificates/domain/certificate_repository.dart';
import '../../certificates/presentation/certificate_card.dart';
import '../../certificates/presentation/document_action.dart';
import '../../certificates/presentation/opening_action.dart';
import '../../certificates/presentation/status_badge.dart';
import '../../issuance/domain/anchoring_repository.dart';
import '../../issuance/domain/issuance_repository.dart';
import '../../issuance/presentation/anchoring_panel.dart';
import '../../issuance/presentation/issuance_screen.dart';
import '../../revocation/domain/revocation_repository.dart';
import '../../revocation/presentation/revocation_panel.dart';
import '../domain/institution_repository.dart';
import 'membership_label.dart';

class InstitutionWorkspace extends StatefulWidget {
  const InstitutionWorkspace({
    required this.userId,
    required this.repository,
    required this.issuance,
    required this.picker,
    required this.store,
    required this.onSessionExpired,
    this.documents,
    this.sessionChanges,
    this.anchoring,
    this.revocations,
    this.revocationKeys,
    this.anchorStore,
    this.openings,
    this.openingTransfer,
    super.key,
  });
  final String userId;
  final RevocationRepository? revocations;
  final RevocationKeyStore? revocationKeys;
  final AnchoringRepository? anchoring;
  final AnchorReceiptStore? anchorStore;
  final OpeningRepository? openings;
  final OpeningTransfer? openingTransfer;
  final InstitutionRepository repository;
  final IssuanceRepository issuance;
  final PdfPicker picker;
  final PendingAttemptStore store;
  final CertificateDocumentRepository? documents;
  final VoidCallback onSessionExpired;
  final Listenable? sessionChanges;
  @override
  State<InstitutionWorkspace> createState() => _InstitutionWorkspaceState();
}

class _InstitutionWorkspaceState extends State<InstitutionWorkspace>
    with WidgetsBindingObserver {
  late Future<List<InstitutionMembership>> _members;
  Future<CertificateWallet>? _issued;
  String? _active;
  String? _documentId;
  String? _anchorId;
  String? _revocationId;
  String? _openingId;
  bool _opening = false;
  final _revoked = <String>{};
  CertificateValidity _validity(Certificate c) => _revoked.contains(c.id)
      ? CertificateValidity.revoked
      : c.validityAt(DateTime.now());
  int _generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.sessionChanges?.addListener(_refresh);
    _read();
  }

  void _read() {
    final generation = ++_generation;
    _issued = null;
    _revoked.clear();
    _documentId = null;
    _anchorId = null;
    _revocationId = null;
    _openingId = null;
    _members = widget.repository.readMemberships(widget.userId);
    unawaited(
      _members.then((members) {
        if (!mounted || generation != _generation) return;
        if (!members.any((m) => m.id == _active)) {
          _active = members.firstOrNull?.id;
        }
        if (_active != null) setState(_readIssued);
      }, onError: (Object _, StackTrace _) {}),
    );
  }

  void _readIssued() {
    _issued = widget.repository.readIssued(_active!);
    unawaited(
      _issued!.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
  }

  void _refresh() => setState(_read);

  @override
  void didUpdateWidget(InstitutionWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionChanges != widget.sessionChanges) {
      oldWidget.sessionChanges?.removeListener(_refresh);
      widget.sessionChanges?.addListener(_refresh);
    }
    if (oldWidget.userId != widget.userId ||
        oldWidget.repository != widget.repository) {
      _active = null;
      _read();
    }
  }

  Future<void> _issue(InstitutionMembership member) async {
    if (_opening) return;
    _opening = true;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: RouteSettings(
          name: AppRouter.issuanceRoute,
          arguments: member.id,
        ),
        builder: (_) => IssuanceScreen(
          userId: widget.userId,
          institution: member,
          institutions: widget.repository,
          repository: widget.issuance,
          picker: widget.picker,
          store: widget.store,
          onSessionExpired: widget.onSessionExpired,
          sessionChanges: widget.sessionChanges,
          onConfirmed: _refresh,
        ),
      ),
    );
    _opening = false;
    if (mounted) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _generation++;
    widget.sessionChanges?.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: 'Certificados emitidos',
      onBack: () => Navigator.pop(context),
      onRefresh: _refresh,
      textScale: MediaQuery.textScalerOf(context).scale(1),
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: FutureBuilder<List<InstitutionMembership>>(
              future: _members,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const ReadLoading(label: 'Comprobando membresías');
                }
                if (snapshot.hasError) {
                  return ReadError(
                    message: 'No pudimos cargar tus instituciones.',
                    onRetry: _refresh,
                  );
                }
                final members = snapshot.data!;
                if (members.isEmpty) {
                  return const ReadEmpty(
                    title: 'Sin membresías institucionales',
                    message: 'Tu cuenta mantiene su wallet de titular. Una preferencia de registro no concede permisos institucionales.',
                  );
                }
                final selected = members
                    .where((m) => m.id == _active)
                    .firstOrNull;
                if (selected == null) {
                  return const ReadLoading(label: 'Seleccionando institución');
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ESPACIO INSTITUCIONAL',
                      style: AppTypography.eyebrow,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DropdownButtonFormField<String>(
                      key: ValueKey(('institution-selector', _active)),
                      initialValue: _active,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Institución activa',
                        prefixIcon: Icon(AppIcons.issuer, size: 22),
                      ),
                      items: members
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.id,
                              child: Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id != null) {
                          setState(() {
                            _active = id;
                            _documentId = null;
                            _anchorId = null;
                            _revocationId = null;
                            _openingId = null;
                            _readIssued();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      child: Text(selected.name, style: AppTypography.greeting),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selected.displayLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.institutionAccent,
                      ),
                    ),
                    if (!selected.canIssue)
                      Notice(selected.blockReason, tone: NoticeTone.warning),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Emitir certificado',
                      icon: AppIcons.add,
                      onPressed: selected.canIssue
                          ? () => _issue(selected)
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    if (_issued != null)
                      FutureBuilder<CertificateWallet>(
                        key: ValueKey(_active),
                        future: _issued,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const ReadLoading(
                              label: 'Cargando certificados emitidos',
                            );
                          }
                          if (snapshot.hasError) {
                            return ReadError(
                              message: 'No pudimos cargar los certificados emitidos.',
                              onRetry: () => setState(_readIssued),
                            );
                          }
                          final wallet = snapshot.data!;
                          if (wallet.total == 0) {
                            return const ReadEmpty(
                              title: 'Todavía no hay certificados emitidos',
                              message: 'Las emisiones confirmadas de esta institución aparecerán aquí.',
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Divider(),
                              const SizedBox(height: AppSpacing.xl),
                              const Text(
                                'Emisiones',
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Últimos ${wallet.certificates.length} de ${wallet.total} · Límite 50',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              for (final c in wallet.certificates)
                                Card(
                                  margin: const EdgeInsets.only(
                                    bottom: AppSpacing.lg,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.lg,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 12,
                                          runSpacing: 8,
                                          children: [
                                            StatusBadge(
                                              validity: _validity(c),
                                              compact: true,
                                            ),
                                            Text(
                                              'Referencia: ${c.id.substring(0, 8)}',
                                              style: AppTypography.caption,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Semantics(
                                          header: true,
                                          child: Text(
                                            c.title,
                                            style: AppTypography.credential
                                                .copyWith(fontSize: 21),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Emitido: ${certificateDate(c.issuedAt)}',
                                          style: AppTypography.caption,
                                        ),
                                        const SizedBox(height: 12),
                                        if (widget.revocations != null &&
                                            widget.revocationKeys != null &&
                                            selected.canRevoke)
                                          if (_revocationId != c.id)
                                            TextButton.icon(
                                              style: TextButton.styleFrom(
                                                alignment: Alignment.centerLeft,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                    ),
                                                foregroundColor:
                                                    AppColors.errorText,
                                              ),
                                              icon: const Icon(
                                                AppIcons.revoked,
                                                size: 20,
                                              ),
                                              onPressed: () => setState(
                                                () => _revocationId = c.id,
                                              ),
                                              label: const Text(
                                                'Revocación / consultar estado',
                                              ),
                                            )
                                          else
                                            RevocationPanel(
                                              key: ValueKey((
                                                'revocation',
                                                widget.userId,
                                                _active,
                                                c.id,
                                              )),
                                              scope: RevocationScope(
                                                widget.userId,
                                                _active!,
                                                c.id,
                                              ),
                                              certificateTitle: c.title,
                                              repository: widget.revocations!,
                                              onRevoked: () {
                                                if (!_revoked.contains(c.id)) {
                                                  setState(
                                                    () => _revoked.add(c.id),
                                                  );
                                                }
                                              },
                                              keys: widget.revocationKeys!,
                                              onSessionExpired:
                                                  widget.onSessionExpired,
                                              sessionChanges:
                                                  widget.sessionChanges,
                                            ),
                                        if (widget.anchoring != null &&
                                            widget.anchorStore != null &&
                                            selected.canIssue)
                                          if (_anchorId != c.id)
                                            TextButton.icon(
                                              style: TextButton.styleFrom(
                                                alignment: Alignment.centerLeft,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                    ),
                                              ),
                                              icon: const Icon(
                                                Icons.hub_outlined,
                                                size: 20,
                                              ),
                                              onPressed: () => setState(
                                                () => _anchorId = c.id,
                                              ),
                                              label: Text(
                                                _validity(c) ==
                                                        CertificateValidity
                                                            .valid
                                                    ? 'Solicitar anclaje / consultar operación'
                                                    : 'Consultar operación de anclaje',
                                              ),
                                            )
                                          else
                                            AnchoringPanel(
                                              key: ValueKey((
                                                widget.userId,
                                                _active,
                                                c.id,
                                              )),
                                              scope: AnchorScope(
                                                widget.userId,
                                                _active!,
                                                c.id,
                                              ),
                                              canRequest:
                                                  _validity(c) ==
                                                  CertificateValidity.valid,
                                              repository: widget.anchoring!,
                                              store: widget.anchorStore!,
                                              onSessionExpired:
                                                  widget.onSessionExpired,
                                              sessionChanges:
                                                  widget.sessionChanges,
                                            ),
                                        if (widget.openings != null &&
                                            selected.canIssue &&
                                            _openingId != c.id)
                                          TextButton.icon(
                                            style: TextButton.styleFrom(
                                              alignment: Alignment.centerLeft,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.key_rounded,
                                              size: 20,
                                            ),
                                            onPressed: () => setState(
                                              () => _openingId = c.id,
                                            ),
                                            label: const Text(
                                              'Consultar apertura privada',
                                            ),
                                          ),
                                        if (widget.openings != null &&
                                            widget.openingTransfer != null &&
                                            selected.canIssue &&
                                            _openingId == c.id)
                                          OpeningAction(
                                            key: ValueKey((
                                              'opening',
                                              widget.userId,
                                              _active,
                                              c.id,
                                            )),
                                            userId: widget.userId,
                                            certificateId: c.id,
                                            repository: widget.openings!,
                                            transfer: widget.openingTransfer!,
                                            onSessionExpired:
                                                widget.onSessionExpired,
                                            sessionChanges:
                                                widget.sessionChanges,
                                          ),
                                        if (widget.documents != null &&
                                            selected.canIssue &&
                                            _documentId != c.id)
                                          TextButton.icon(
                                            style: TextButton.styleFrom(
                                              alignment: Alignment.centerLeft,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              AppIcons.document,
                                              size: 20,
                                            ),
                                            onPressed: () => setState(
                                              () => _documentId = c.id,
                                            ),
                                            label: const Text('Consultar PDF'),
                                          ),
                                        if (widget.documents != null &&
                                            selected.canIssue &&
                                            _documentId == c.id)
                                          DocumentAction(
                                            key: ValueKey((
                                              widget.userId,
                                              _active,
                                              c.id,
                                            )),
                                            userId: widget.userId,
                                            certificateId: c.id,
                                            repository: widget.documents!,
                                            onSessionExpired:
                                                widget.onSessionExpired,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
