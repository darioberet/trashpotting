import 'dart:async';

import 'package:geocoding/geocoding.dart' as geo;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';

import '../core/geo_utils.dart';
import '../models/trashpot_report.dart';
import '../repositories/leaderboard_repository.dart' show pointsPerReport;
import '../repositories/report_repository.dart';
import '../routes.dart';
import '../services/location_service.dart';
import '../services/media_picker_service.dart';
import '../services/report_service.dart';
import '../services/image_processing_service.dart';
import '../state/app_session.dart';
import '../state/segnala_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/illustration.dart';
import '../widgets/local_photo.dart';
import '../widgets/app_button.dart';
import '../widgets/image_source_bottom_sheet.dart';
import '../widgets/tab_header.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// Segnala a tutto schermo, aperta dal pulsante giallo della Mappa (e dagli
/// inviti "Fai la prima segnalazione"). Dopo l'invio mostra il riepilogo
/// ([SegnalaInviata]): la segnalazione è in attesa di approvazione.
class SegnalaPage extends StatefulWidget {
  const SegnalaPage({super.key});

  @override
  State<SegnalaPage> createState() => _SegnalaPageState();
}

class _SegnalaPageState extends State<SegnalaPage> {
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: _submitted
            ? SegnalaInviata(
                onAnother: () => setState(() => _submitted = false),
              )
            : SegnalaScreen(
                onSubmitted: () => setState(() => _submitted = true),
              ),
      ),
    );
  }
}

/// Riepilogo dopo l'invio: la segnalazione aspetta l'approvazione, poi
/// compare sulla mappa e arriva il punto.
class SegnalaInviata extends StatelessWidget {
  const SegnalaInviata({super.key, required this.onAnother});

  /// "Segnala un altro trashpot": torna al modulo vuoto.
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: IllustratedMessage(
          illustration: SvgPicture.asset('assets/onboarding/segnala.svg'),
          badge: (
            icon: AppIcons.pending,
            label: l10n.mapSubmittedBadge,
            bg: AppColors.yellowLight,
            fg: AppColors.yellowText,
          ),
          title: l10n.mapSubmittedTitle,
          message: l10n.mapSubmittedBody,
          note: IllustratedNote(
            icon: AppIcons.starFilled,
            boldLead: l10n.mapSubmittedNoteLead,
            text: l10n.mapSubmittedNoteText(pointsPerReport),
            bg: AppColors.greenLight,
            fg: AppColors.greenDark,
            iconBg: AppColors.yellow,
            iconFg: AppColors.onYellow,
          ),
          primary: AppButton(
            label: l10n.mapBackToMap,
            icon: AppIcons.map,
            onPressed: () => context.go(AppRoutes.mappa),
          ),
          secondary: [
            TextButton(
              onPressed: () => context.go(AppRoutes.mieSegnalazioni),
              child: Text(l10n.profileMyReports),
            ),
            TextButton(
              onPressed: onAnother,
              child: Text(l10n.mapReportAnother),
            ),
          ],
        ),
      ),
    );
  }
}

class SegnalaScreen extends StatefulWidget {
  SegnalaScreen({
    super.key,
    this.onSubmitted,
    ReportService? reportService,
    MediaPickerService? mediaPickerService,
    LocationService? locationService,
    ImageProcessingService? imageProcessingService,
    ReportRepository? reportRepository,
  }) : _reportRepository = reportRepository ?? FirestoreReportRepository(),
       _reportService = reportService ?? ReportService(),
       _mediaPickerService = mediaPickerService ?? MediaPickerService(),
       _locationService = locationService ?? LocationService(),
       _imageProcessingService =
           imageProcessingService ?? const ImageProcessingService();

  final ReportRepository _reportRepository;
  final ReportService _reportService;
  final MediaPickerService _mediaPickerService;
  final LocationService _locationService;
  final ImageProcessingService _imageProcessingService;

  /// Chiamata dopo un invio riuscito.
  final VoidCallback? onSubmitted;

  @override
  State<SegnalaScreen> createState() => _SegnalaScreenState();
}

class _SegnalaScreenState extends State<SegnalaScreen> {
  final _note = TextEditingController();
  late final SegnalaViewModel _viewModel;
  int _seenInfoToken = 0;
  int _seenErrorToken = 0;
  bool _resolvingPosition = false;
  // Sezione "Info aggiuntive" aperta.
  bool _showExtras = false;

  /// Segnalazione attiva più vicina, se ce n'è una entro
  /// [duplicateRadiusMeters] dalla posizione attuale.
  ({TrashpotReport report, int meters})? _nearbyNotice;

  Future<void> _loadNearby(double lat, double lng) async {
    try {
      final nearby = await widget._reportRepository.findActiveNearby(
        latitude: lat,
        longitude: lng,
      );
      if (!mounted) return;
      if (nearby.isEmpty) {
        setState(() => _nearbyNotice = null);
        return;
      }
      final closest = nearby.reduce(
        (a, b) =>
            haversineKm(lat, lng, a.lat, a.lng) <=
                haversineKm(lat, lng, b.lat, b.lng)
            ? a
            : b,
      );
      setState(
        () => _nearbyNotice = (
          report: closest,
          meters: (haversineKm(lat, lng, closest.lat, closest.lng) * 1000)
              .round(),
        ),
      );
    } catch (_) {
      // È solo un aiuto: senza, al momento dell'invio c'è comunque il dialog.
    }
  }

  @override
  void initState() {
    super.initState();
    _viewModel = SegnalaViewModel(reportService: widget._reportService);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_resolvePosition(silent: true));
    });
  }

  /// Avvisa se entro [duplicateRadiusMeters] c'è già una segnalazione attiva.
  /// Restituisce true se si può procedere con l'invio.
  Future<bool> _confirmNotDuplicate() async {
    final lat = _viewModel.latitude;
    final lng = _viewModel.longitude;
    if (lat == null || lng == null) return true;
    // L'avviso è già nella pagina: chi invia lo ha visto.
    if (_nearbyNotice != null) return true;

    List<TrashpotReport> nearby;
    try {
      nearby = await widget._reportRepository.findActiveNearby(
        latitude: lat,
        longitude: lng,
      );
    } catch (_) {
      return true; // il controllo è un aiuto, non deve bloccare l'invio
    }
    if (nearby.isEmpty || !mounted) return true;

    final closest = nearby.reduce(
      (a, b) =>
          haversineKm(lat, lng, a.lat, a.lng) <=
              haversineKm(lat, lng, b.lat, b.lng)
          ? a
          : b,
    );
    final meters = (haversineKm(lat, lng, closest.lat, closest.lng) * 1000)
        .round();

    final choice = await showDialog<_DuplicateChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.mapDuplicateTitle),
        content: Text(
          '${ctx.l10n.mapDuplicateBody(meters)}\n\n'
          '«${closest.title}»'
          '${nearby.length > 1 ? '\n\n${ctx.l10n.mapDuplicateOthers(nearby.length - 1)}' : ''}'
          '\n\n${ctx.l10n.mapDuplicateHint}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_DuplicateChoice.sendAnyway),
            child: Text(ctx.l10n.mapDuplicateSendAnyway),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(_DuplicateChoice.open),
            child: Text(ctx.l10n.mapDuplicateOpen),
          ),
        ],
      ),
    );
    if (!mounted) return false;
    if (choice == _DuplicateChoice.open) {
      context.push('${AppRoutes.reportDetail}/${closest.id}');
      return false;
    }
    return choice == _DuplicateChoice.sendAnyway;
  }

  Future<void> _send() async {
    if (_viewModel.sending) return;
    final session = AppSessionScope.of(context);

    final hasLocation = await _resolvePosition(forceRefresh: true);
    if (!hasLocation || !mounted) return;

    if (!await _confirmNotDuplicate() || !mounted) return;

    await _viewModel.submit(
      firebaseReady: session.firebaseReady,
      note: _note.text,
      uid: session.currentUserId,
      username: session.username,
    );

    if (!mounted) return;

    if (_viewModel.infoToken > _seenInfoToken && _viewModel.lastInfo != null) {
      _seenInfoToken = _viewModel.infoToken;
      final submitted =
          _viewModel.lastInfo == SegnalaViewModel.submittedMessage;
      // Con il riepilogo a tutta pagina lo snackbar sarebbe un doppione.
      if (!submitted || widget.onSubmitted == null) {
        session.publishInfo(_viewModel.lastInfo!);
      }
      if (submitted) {
        unawaited(HapticFeedback.mediumImpact());
        _note.clear();
        _showExtras = false;
        _viewModel.clearDraftExtras();
        widget.onSubmitted?.call();
      }
    }
    if (_viewModel.errorToken > _seenErrorToken &&
        _viewModel.lastError != null) {
      _seenErrorToken = _viewModel.errorToken;
      session.publishError(
        _viewModel.lastError!,
        fallback: _viewModel.lastErrorFallback,
      );
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final session = AppSessionScope.of(context);
    try {
      final path = await widget._mediaPickerService.pickImagePath(source);
      if (!mounted || path == null) return;
      _viewModel.setPhotoPath(path);
      session.publishInfo(context.l10n.mapPhotoAttached);

      if (kDebugMode) {
        final estimatedBytes = await widget._imageProcessingService
            .estimateCompressedSizeBytes(path);
        if (!mounted || estimatedBytes == null) return;
        final kb = estimatedBytes / 1024;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('DEBUG — stima: ${kb.toStringAsFixed(1)} KB'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      session.publishError(e, fallback: context.l10n.mapPhotoPickError);
    }
  }

  Future<void> _choosePhotoSource() async {
    final source = await showImageSourceBottomSheet(context);
    if (source != null) await _pickPhoto(source);
  }

  Future<bool> _resolvePosition({
    bool silent = false,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _viewModel.latitude != null &&
        _viewModel.longitude != null) {
      return true;
    }
    if (_resolvingPosition) return true;
    final session = AppSessionScope.of(context);
    final l10n = context.l10n;
    setState(() => _resolvingPosition = true);
    try {
      final p = await widget._locationService.getCurrentPosition();
      if (!mounted) return false;
      String? resolvedAddress;
      try {
        final placemarks = await geo.placemarkFromCoordinates(
          p.latitude,
          p.longitude,
        );
        if (placemarks.isNotEmpty) {
          final pm = placemarks.first;
          final parts = [
            if ((pm.street ?? '').isNotEmpty) pm.street,
            if ((pm.locality ?? '').isNotEmpty) pm.locality,
          ];
          if (parts.isNotEmpty) resolvedAddress = parts.join(', ');
        }
      } catch (_) {}
      _viewModel.setLocation(
        latitude: p.latitude,
        longitude: p.longitude,
        address: resolvedAddress,
        accuracy: p.accuracy,
      );
      unawaited(_loadNearby(p.latitude, p.longitude));
      if (!silent) session.publishInfo(l10n.mapGpsAcquired);
      return true;
    } catch (e) {
      if (!mounted) return false;
      session.publishError(e, fallback: l10n.mapLocationError);
      return false;
    } finally {
      if (mounted) setState(() => _resolvingPosition = false);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final steps = (
          photo: _viewModel.photoPath != null,
          position: _viewModel.latitude != null && _viewModel.longitude != null,
          size: _viewModel.size != null,
        );
        final ready = [
          steps.photo,
          steps.position,
          steps.size,
        ].where((s) => s).length;
        final nearby = _nearbyNotice;

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Stack(
            children: [
              Column(
                children: [
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 56,
                            child: Row(
                              children: [
                                HeaderCircleButton(
                                  icon: AppIcons.close,
                                  tooltip: context.l10n.commonClose,
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      context.l10n.mapReportTitle,
                                      style: const TextStyle(
                                        fontSize: 26,
                                        height: 32 / 26,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.greenLight,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    context.l10n.mapReadyCount(ready),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.greenDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StepBar(
                                  label: context.l10n.mapStepPhoto,
                                  done: steps.photo,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _StepBar(
                                  label: context.l10n.mapStepPosition,
                                  done: steps.position,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _StepBar(
                                  label: context.l10n.mapStepSize,
                                  done: steps.size,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: _viewModel.sending,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          _PhotoUploadArea(
                            photoPath: _viewModel.photoPath,
                            onTap: _choosePhotoSource,
                          ),
                          const SizedBox(height: 14),
                          _GpsCard(
                            resolving: _resolvingPosition,
                            latitude: _viewModel.latitude,
                            longitude: _viewModel.longitude,
                            address: _viewModel.address,
                            accuracy: _viewModel.accuracy,
                            onRefresh: () =>
                                _resolvePosition(forceRefresh: true),
                          ),
                          if (nearby != null) ...[
                            const SizedBox(height: 14),
                            _NearbyNotice(
                              meters: nearby.meters,
                              pending: nearby.report.pendingApproval,
                              onOpen: () => context.push(
                                '${AppRoutes.reportDetail}/${nearby.report.id}',
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Semantics(
                            header: true,
                            child: Text(
                              context.l10n.mapHowMuch,
                              style: _sectionTitleStyle,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _SizeSelector(
                            selected: _viewModel.size,
                            onSelected: _viewModel.setSize,
                          ),
                          const SizedBox(height: 18),
                          _ExtrasSection(
                            open: _showExtras,
                            filled: [
                              _viewModel.reportType != null,
                              _viewModel.place != null,
                              _viewModel.parking != null,
                              _note.text.trim().isNotEmpty,
                            ].where((f) => f).length,
                            onToggle: () =>
                                setState(() => _showExtras = !_showExtras),
                            children: [
                              Text(
                                context.l10n.mapWhatTrash,
                                style: _fieldTitleStyle,
                              ),
                              const SizedBox(height: 10),
                              _TypeSelector(
                                selected: _viewModel.reportType,
                                onSelected: _viewModel.setReportType,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                context.l10n.mapWhereIsIt,
                                style: _fieldTitleStyle,
                              ),
                              const SizedBox(height: 10),
                              _OptionChips<ReportPlace>(
                                options: [
                                  for (final a in ReportPlace.values)
                                    (
                                      value: a,
                                      label: a.label,
                                      icon: AppIcons.forPlace(a),
                                    ),
                                ],
                                selected: _viewModel.place,
                                onSelected: _viewModel.setPlace,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                context.l10n.mapParkingNearby,
                                style: _fieldTitleStyle,
                              ),
                              const SizedBox(height: 10),
                              _OptionChips<bool>(
                                options: [
                                  (
                                    value: true,
                                    label: context.l10n.commonYes,
                                    icon: AppIcons.parking,
                                  ),
                                  (
                                    value: false,
                                    label: context.l10n.commonNo,
                                    icon: AppIcons.close,
                                  ),
                                ],
                                selected: _viewModel.parking,
                                onSelected: _viewModel.setParking,
                              ),
                              const SizedBox(height: 18),
                              TextField(
                                controller: _note,
                                onChanged: (_) => setState(() {}),
                                maxLines: 4,
                                minLines: 2,
                                maxLength: 300,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  labelText: context.l10n.mapDescription,
                                  hintText: context.l10n.mapDescriptionHint,
                                  alignLabelWithHint: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  _StickyBottomBar(sending: _viewModel.sending, onSend: _send),
                ],
              ),
              if (_viewModel.sending)
                const Positioned.fill(child: ColoredBox(color: Colors.black12)),
            ],
          ),
        );
      },
    );
  }
}

// ─── Sub-widgets ────────────────────────────────────────────────────────────

/// Un passo della barra in alto: segmento verde e spunta quando è fatto.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '$label: ${done ? context.l10n.mapStepDone : context.l10n.mapStepTodo}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 6,
            decoration: BoxDecoration(
              color: done ? AppColors.greenBrand : AppColors.mintBorder,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (done) ...[
                const Icon(
                  AppIcons.check,
                  size: 13,
                  color: AppColors.greenDark,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.greenDark : AppColors.textDisabled,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoUploadArea extends StatelessWidget {
  const _PhotoUploadArea({required this.photoPath, required this.onTap});

  final String? photoPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path != null) {
      return Semantics(
        label: context.l10n.mapPhotoAttachedLabel,
        image: true,
        child: SizedBox(
          height: 172,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(image: localPhotoProvider(path), fit: BoxFit.cover),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Material(
                    color: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 3,
                    shadowColor: AppColors.textPrimary.withAlpha(80),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: onTap,
                      child: SizedBox(
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                AppIcons.camera,
                                size: 18,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.mapChangePhoto,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: context.l10n.mapAddPhotoLabel,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: CustomPaint(
            painter: const _DashedBorderPainter(
              color: AppColors.mintBorder,
              radius: 24,
            ),
            child: SizedBox(
              height: 172,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.yellowEdge,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      AppIcons.cameraFilled,
                      size: 26,
                      color: AppColors.onYellow,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.mapTakeOrChoosePhoto,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.mapPhotoPrivacyHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordo tratteggiato arrotondato (foto mancante, "Aggiungi descrizione").
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _GpsCard extends StatelessWidget {
  const _GpsCard({
    required this.resolving,
    required this.latitude,
    required this.longitude,
    this.address,
    this.accuracy,
    this.onRefresh,
  });

  final bool resolving;
  final double? latitude;
  final double? longitude;
  final String? address;
  final double? accuracy;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final hasPosition = latitude != null && longitude != null;
    final title = resolving
        ? context.l10n.mapGpsResolving
        : !hasPosition
        ? context.l10n.mapGpsUnavailable
        : address ??
              '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}';
    final subtitle = resolving
        ? context.l10n.mapGpsWait
        : !hasPosition
        ? context.l10n.mapGpsTapToRetry
        : accuracy != null
        ? context.l10n.mapGpsAccuracy(accuracy!.round())
        : 'GPS';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: hasPosition ? AppColors.greenBrand : AppColors.mintBorder,
              borderRadius: BorderRadius.circular(12),
            ),
            child: resolving
                ? const Padding(
                    padding: EdgeInsets.all(11),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(AppIcons.place, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 19 / 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.greenDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    height: 16 / 12,
                    color: AppColors.greenDark.withAlpha(190),
                  ),
                ),
              ],
            ),
          ),
          if (onRefresh != null)
            IconButton(
              tooltip: context.l10n.mapGpsRefresh,
              onPressed: resolving ? null : onRefresh,
              icon: const Icon(
                AppIcons.myLocation,
                size: 22,
                color: AppColors.greenDark,
              ),
            ),
        ],
      ),
    );
  }
}

/// "C'è già una segnalazione a 40 m": invito a confermare quella invece di
/// crearne un doppione. Se è ancora in approvazione non si può confermare.
class _NearbyNotice extends StatelessWidget {
  const _NearbyNotice({
    required this.meters,
    required this.onOpen,
    this.pending = false,
  });

  final int meters;
  final VoidCallback onOpen;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(AppIcons.info, size: 18, color: AppColors.purpleDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      height: 18 / 13,
                      color: AppColors.purpleDark,
                    ),
                    children: [
                      TextSpan(
                        text: '${context.l10n.mapNearbyAlready(meters)} ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: pending
                            ? context.l10n.mapNearbyPending
                            : context.l10n.mapNearbyConfirm(pointsPerVote),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onOpen,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.purple,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    textStyle: const TextStyle(
                      fontFamily: kAppFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(context.l10n.mapViewReport),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyBottomBar extends StatelessWidget {
  const _StickyBottomBar({required this.sending, required this.onSend});

  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 14, 16, 18 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: AppButton(
        label: sending ? context.l10n.mapSending : context.l10n.mapSendReport,
        icon: AppIcons.send,
        badge: sending ? null : context.l10n.mapPointsBadge(pointsPerReport),
        loading: sending,
        onPressed: onSend,
      ),
    );
  }
}

/// Tre riquadri grandi per il tipo di rifiuto; quello scelto diventa verde
/// con la spunta gialla.
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selected, required this.onSelected});

  final String? selected;
  final void Function(String?) onSelected;

  // `value` è il testo salvato su Firestore (in italiano, usato anche per
  // l'icona): a schermo si mostra la traduzione.
  static const _types = [
    (
      value: 'Rifiuti abbandonati',
      bg: AppColors.greenLight,
      fg: AppColors.greenDark,
    ),
    (value: 'Discarica abusiva', bg: Color(0xFFFFE7D6), fg: Color(0xFF8A3B0A)),
    (
      value: 'Rifiuti pericolosi',
      bg: AppColors.purpleLight,
      fg: AppColors.purpleDark,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, t) in _types.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _TypeTile(
              label: wasteTypeLabel(t.value),
              icon: AppIcons.forWasteType(t.value),
              bg: t.bg,
              fg: t.fg,
              selected: selected == t.value,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(selected == t.value ? null : t.value);
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Riquadro grande a scelta singola (tipo di rifiuto, quantità): quello
/// scelto diventa verde con la spunta gialla.
class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final String? subtitle;
  final Color bg;
  final Color fg;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? Colors.white : fg;
    return Semantics(
      button: true,
      selected: selected,
      label: subtitle == null ? label : '$label, $subtitle',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 124),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenBrand : bg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: selected ? AppColors.greenDark : Colors.transparent,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 14,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withAlpha(41)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(icon, size: 26, color: textColor),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              height: 15 / 12,
                              fontWeight: FontWeight.w600,
                              color: textColor.withAlpha(200),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.yellow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        AppIcons.check,
                        size: 14,
                        color: AppColors.onYellow,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _DuplicateChoice { open, sendAnyway }

const _sectionTitleStyle = TextStyle(
  fontSize: 17,
  height: 22 / 17,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.3,
  color: AppColors.textPrimary,
);

const _fieldTitleStyle = TextStyle(
  fontSize: 15,
  height: 20 / 15,
  fontWeight: FontWeight.w800,
  color: AppColors.textPrimary,
);

/// Quantità di rifiuti (obbligatoria): tre riquadri con le persone che
/// servono.
class _SizeSelector extends StatelessWidget {
  const _SizeSelector({required this.selected, required this.onSelected});

  final ReportSize? selected;
  final void Function(ReportSize?) onSelected;

  @override
  Widget build(BuildContext context) {
    // Stessa altezza per i tre riquadri anche se un'etichetta va a capo.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in ReportSize.values.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _TypeTile(
                label: s.label,
                subtitle: s.people,
                icon: AppIcons.forSize(s),
                bg: AppColors.greenLight,
                fg: AppColors.greenDark,
                selected: selected == s,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(selected == s ? null : s);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Info aggiuntive": tipo, luogo, parcheggio e descrizione, tutti
/// facoltativi. Chiusa all'inizio per tenere la schermata corta; il numero
/// dice quante ne sono state compilate.
class _ExtrasSection extends StatelessWidget {
  const _ExtrasSection({
    required this.open,
    required this.filled,
    required this.onToggle,
    required this.children,
  });

  final bool open;
  final int filled;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mintBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.info,
                        size: 20,
                        color: AppColors.greenDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.mapExtrasTitle,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.greenDark,
                              ),
                            ),
                            Text(
                              filled == 0
                                  ? context.l10n.mapExtrasEmpty
                                  : context.l10n.mapExtrasFilled(filled),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          AppIcons.dropdown,
                          size: 20,
                          color: AppColors.greenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
        ],
      ),
    );
  }
}

/// Pillole a scelta singola; ritoccare quella scelta la toglie.
class _OptionChips<T> extends StatelessWidget {
  const _OptionChips({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<({T value, String label, IconData icon})> options;
  final T? selected;
  final void Function(T?) onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          _OptionChip(
            label: o.label,
            icon: o.icon,
            selected: selected == o.value,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(selected == o.value ? null : o.value);
            },
          ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.greenDark;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.greenBrand : AppColors.greenLight,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
