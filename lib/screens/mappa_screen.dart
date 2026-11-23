import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/geo_utils.dart';
import '../core/map_style.dart';
import '../core/marker_clustering.dart';
import '../core/marker_icons.dart';
import '../maps_android_init.dart';
import '../models/report_filter.dart';
import '../models/trashpot_report.dart';
import '../repositories/leaderboard_repository.dart' show pointsPerCleanup;
import '../repositories/report_repository.dart';
import '../routes.dart';
import '../services/location_service.dart';
import '../services/push_service.dart';
import '../widgets/location_gate.dart';
import '../widgets/report_card.dart';
import '../widgets/skeleton.dart';
import '../widgets/state_message.dart';
import '../widgets/tab_header.dart';
import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../theme/app_icons.dart';

class MappaScreen extends StatefulWidget {
  const MappaScreen({super.key, this.reportRepository});

  /// Sostituibile nei test; di default Firestore.
  final ReportRepository? reportRepository;

  @override
  State<MappaScreen> createState() => _MappaScreenState();
}

class _MappaScreenState extends State<MappaScreen> {
  GoogleMapController? _mapController;
  final _locationService = LocationService();
  late final ReportRepository _reportRepository =
      widget.reportRepository ?? FirestoreReportRepository();
  bool _resolvingGps = false;
  LatLng? _initialTarget;
  LatLng? _userPosition;
  bool _mapMountReady = false;

  Set<Marker> _displayMarkers = {};
  List<TrashpotReport> _lastReports = const [];
  String? _lastMarkersSignature;
  int _clusterEpoch = 0;

  static const _fallbackTarget = LatLng(42.5, 12.5); // centro Italia
  static const _radiusPrefsKey = 'map_radius_km';
  // v2: con il gruppo "Evento" separato da "In corso".
  static const _statusPrefsKey = 'map_status_groups_v2';
  final _preferences = SharedPreferencesAsync();
  int _radiusKm = defaultReportRadiusKm;
  Set<ReportStatusGroup> _statusGroups = {...defaultReportStatusGroups};

  // Lo stream va memorizzato: ricrearlo a ogni build (es. dopo il
  // setState del clustering) riaprirebbe tutte le query Firestore.
  Stream<List<TrashpotReport>>? _reportsStream;
  String? _reportsStreamKey;

  Stream<List<TrashpotReport>> _reportsStreamFor(LatLng? center) {
    // Gli stati fanno parte della chiave: cambiando filtro si riapre la
    // query, perché è Firestore a filtrare (gli stati esclusi non si leggono).
    final groups = (_statusGroups.map((g) => g.name).toList()..sort()).join();
    final key = center == null
        ? 'recent'
        : '${center.latitude},${center.longitude},$_radiusKm,$groups';
    if (key != _reportsStreamKey || _reportsStream == null) {
      _reportsStreamKey = key;
      _reportsStream = center == null
          ? _reportRepository.watchReports()
          : _reportRepository.watchReportsNear(
              latitude: center.latitude,
              longitude: center.longitude,
              radiusKm: _radiusKm.toDouble(),
              statusGroups: _statusGroups,
            );
    }
    return _reportsStream!;
  }

  Future<void> _loadFilters() async {
    try {
      final radius = await _preferences.getInt(_radiusPrefsKey);
      final groups = await _preferences.getStringList(_statusPrefsKey);
      if (!mounted) return;
      setState(() {
        if (radius != null && reportRadiusOptionsKm.contains(radius)) {
          _radiusKm = radius;
        }
        if (groups != null) {
          _statusGroups = ReportStatusGroup.values
              .where((g) => groups.contains(g.name))
              .toSet();
        }
      });
    } catch (_) {
      // Preferenze non disponibili: restano i filtri predefiniti.
    }
  }

  /// Dopo un errore di rete: riapre la query.
  void _retryReports() => setState(() => _reportsStream = null);

  void _setRadius(int km) {
    if (km == _radiusKm) return;
    setState(() => _radiusKm = km);
    _preferences.setInt(_radiusPrefsKey, km).ignore();
    _fitRadius();
  }

  void _setStatusGroups(Set<ReportStatusGroup> groups) {
    setState(() => _statusGroups = {...groups});
    _preferences
        .setStringList(
          _statusPrefsKey,
          _statusGroups.map((g) => g.name).toList(),
        )
        .ignore();
  }

  /// Inquadra il cerchio del raggio di ricerca attorno all'utente.
  Future<void> _fitRadius() async {
    final c = _mapController;
    final center = _userPosition;
    if (c == null || center == null) return;
    final latDelta = _radiusKm / 110.574;
    final lngDelta =
        _radiusKm / (111.320 * math.cos(center.latitude * math.pi / 180));
    try {
      await c.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              center.latitude - latDelta,
              center.longitude - lngDelta,
            ),
            northeast: LatLng(
              center.latitude + latDelta,
              center.longitude + lngDelta,
            ),
          ),
          24,
        ),
      );
    } catch (_) {}
  }

  static bool get _googleMapsAvailable {
    if (kIsWeb) return true;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return true;
      default:
        return false;
    }
  }

  LatLngBounds? _boundsForReports(Iterable<TrashpotReport> reports) {
    if (reports.isEmpty) return null;
    final pts = reports.map((r) => LatLng(r.lat, r.lng)).toList();
    var south = pts.first.latitude;
    var north = pts.first.latitude;
    var west = pts.first.longitude;
    var east = pts.first.longitude;
    for (final p in pts) {
      south = south < p.latitude ? south : p.latitude;
      north = north > p.latitude ? north : p.latitude;
      west = west < p.longitude ? west : p.longitude;
      east = east > p.longitude ? east : p.longitude;
    }
    const pad = 0.012;
    return LatLngBounds(
      southwest: LatLng(south - pad, west - pad),
      northeast: LatLng(north + pad, east + pad),
    );
  }

  MapType _mapType = MapType.normal;

  void _toggleMapType() {
    HapticFeedback.selectionClick();
    setState(
      () => _mapType = _mapType == MapType.normal
          ? MapType.hybrid
          : MapType.normal,
    );
  }

  /// Il colore del marker dice lo stato; l'icona dice il tipo di rifiuto
  /// finché c'è da pulire, poi l'avanzamento (evento, pulizia, ripulita).
  IconData _markerIcon(TrashpotReport r) =>
      AppIcons.marker(r.status, r.typeLabel);

  void _openReportDetails(String reportId) =>
      context.push('${AppRoutes.reportDetail}/$reportId');

  Future<void> _fitReports(Iterable<TrashpotReport> reports) async {
    final c = _mapController;
    if (c == null) return;
    final bounds = _boundsForReports(reports);
    if (bounds == null) return;
    try {
      await c.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
    } catch (_) {}
  }

  /// Tap su un gruppo: centra e avvicina di due livelli. Inquadrare i punti
  /// del gruppo non basta: con segnalazioni a poche centinaia di metri il
  /// margine di [_boundsForReports] lascia lo zoom invariato.
  Future<void> _zoomIntoCluster(LatLng center) async {
    final c = _mapController;
    if (c == null) return;
    try {
      final zoom = await c.getZoomLevel();
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(center, math.min(zoom + 2, 19)),
      );
    } catch (_) {}
  }

  /// Ricalcola i marker raggruppando (clustering) le segnalazioni vicine
  /// sullo schermo alla zoom/posizione corrente. Va rieseguito quando
  /// cambiano i dati o quando l'utente sposta/zooma la mappa
  /// ([onCameraIdle]), perché la distanza in pixel tra due punti dipende
  /// dal livello di zoom.
  Future<void> _recomputeMarkers(List<TrashpotReport> reports) async {
    final controller = _mapController;
    _lastReports = reports;
    if (controller == null || reports.isEmpty) {
      if (mounted) setState(() => _displayMarkers = {});
      return;
    }

    final epoch = ++_clusterEpoch;
    List<ScreenCoordinate> coords;
    try {
      coords = await Future.wait(
        reports.map(
          (r) => controller.getScreenCoordinate(LatLng(r.lat, r.lng)),
        ),
      );
    } catch (_) {
      return;
    }
    if (!mounted || epoch != _clusterEpoch) return;

    final groups = clusterByScreenDistance<TrashpotReport>(
      items: reports,
      screenPoints: coords,
      positionOf: (r) => LatLng(r.lat, r.lng),
    );

    final markers = <Marker>{};
    for (final group in groups) {
      if (group.isCluster) {
        final counts = <Color, int>{};
        for (final r in group.items) {
          final color = AppColors.statusColor(r.status);
          counts[color] = (counts[color] ?? 0) + 1;
        }
        final icon = await MarkerIconFactory.cluster(countsByColor: counts);
        if (!mounted || epoch != _clusterEpoch) return;
        markers.add(
          Marker(
            markerId: MarkerId(
              'cluster_${group.center.latitude}_${group.center.longitude}_${group.items.length}',
            ),
            position: group.center,
            icon: icon,
            anchor: const Offset(0.5, 0.5),
            onTap: () => _zoomIntoCluster(group.center),
          ),
        );
      } else {
        final r = group.items.first;
        final color = AppColors.statusColor(r.status);
        final icon = await MarkerIconFactory.pin(
          color: color,
          icon: _markerIcon(r),
          // Sull'arancio l'icona bianca non ha contrasto sufficiente.
          iconColor: color == AppColors.amberDot
              ? const Color(0xFF3A1A00)
              : Colors.white,
        );
        if (!mounted || epoch != _clusterEpoch) return;
        markers.add(
          Marker(
            markerId: MarkerId('tp_${r.id}'),
            position: LatLng(r.lat, r.lng),
            icon: icon,
            anchor: MarkerIconFactory.pinAnchor,
            onTap: () => _openReportDetails(r.id),
            infoWindow: InfoWindow(title: r.title, snippet: r.status.label),
          ),
        );
      }
    }

    if (mounted) setState(() => _displayMarkers = markers);
  }

  Future<void> _resolveInitialPosition() async {
    try {
      final p = await _locationService.getCurrentPosition();
      if (!mounted) return;
      final pos = LatLng(p.latitude, p.longitude);
      setState(() {
        _initialTarget ??= pos;
        _userPosition = pos;
      });
      // Se la mappa era già partita dal punto predefinito (posizione arrivata
      // dopo), la si porta sul raggio attorno all'utente.
      unawaited(_fitRadius());
      unawaited(
        PushService.instance.updateApproximateLocation(p.latitude, p.longitude),
      );
    } catch (_) {
      if (!mounted) return;
      // Senza GPS si parte dall'Italia, non da (0,0) in mezzo all'oceano.
      setState(() => _initialTarget ??= _fallbackTarget);
    }
  }

  Future<void> _goToCurrentGpsPosition() async {
    if (_resolvingGps) return;
    final c = _mapController;
    if (c == null) return;

    setState(() => _resolvingGps = true);
    try {
      final p = await _locationService.getCurrentPosition();
      if (!mounted) return;
      final pos = LatLng(p.latitude, p.longitude);
      setState(() => _userPosition = pos);
      await c.animateCamera(CameraUpdate.newLatLngZoom(pos, 16));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('GPS non disponibile: $e')));
    } finally {
      if (mounted) setState(() => _resolvingGps = false);
    }
  }

  @override
  void initState() {
    super.initState();
    final deferMapMount =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    _mapMountReady = !deferMapMount;
    if (deferMapMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await ensureAndroidMapsSdkReady();
          await Future<void>.delayed(const Duration(milliseconds: 120));
          if (mounted) setState(() => _mapMountReady = true);
        });
      });
    }
    _loadFilters();
  }

  bool _locationReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // La posizione si chiede solo quando GPS e permesso sono attivi (vedi
    // LocationReadyScope), e di nuovo appena lo diventano.
    final ready = LocationReadyScope.of(context);
    if (ready && !_locationReady && _userPosition == null) {
      _resolveInitialPosition();
    }
    _locationReady = ready;
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _mapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Niente AppBar sulla Mappa: header e status bar stanno sopra la mappa
    // chiara, quindi icone di sistema scure.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!_googleMapsAvailable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.map, size: 64, color: AppColors.greenBrand),
              const SizedBox(height: 16),
              Text(
                'Google Maps è disponibile su Android, iOS e web.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Esegui l\'app su emulatore/dispositivo o Chrome per vedere la mappa.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_initialTarget == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<List<TrashpotReport>>(
      stream: _reportsStreamFor(_userPosition),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SafeArea(
            child: StateMessage(
              icon: AppIcons.offline,
              title: 'Segnalazioni non disponibili',
              message: 'Controlla la connessione e riprova.',
              actionLabel: 'Riprova',
              actionIcon: AppIcons.refresh,
              onAction: _retryReports,
            ),
          );
        }
        final isStreamLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final rawReports = snapshot.data ?? const <TrashpotReport>[];
        final userPos = _userPosition;
        // Con la posizione, lo stream è già limitato al raggio e ordinato
        // per distanza; senza, mostra le più recenti.
        final reports = rawReports
            .where(
              (r) => _statusGroups.contains(ReportStatusGroup.of(r.status)),
            )
            .toList();
        final counts = <ReportStatusGroup, int>{
          for (final g in _statusGroups) g: 0,
        };
        for (final r in reports) {
          final g = ReportStatusGroup.of(r.status);
          if (g != null) counts[g] = (counts[g] ?? 0) + 1;
        }
        final countLabel = reports.length == 1
            ? '1 segnalazione'
            : '${reports.length} segnalazioni';
        final subtitle = userPos == null
            ? '$countLabel recenti · posizione non disponibile'
            : '$countLabel entro $_radiusKm km';
        final allStatuses =
            _statusGroups.length == ReportStatusGroup.values.length;
        // Il passo più utile quando non c'è niente: allargare il raggio,
        // poi mostrare tutti gli stati, infine segnalare.
        final widerRadius = reportRadiusOptionsKm
            .where((km) => km > _radiusKm)
            .firstOrNull;
        final ({String label, IconData icon, VoidCallback onTap}) emptyAction =
            userPos != null && widerRadius != null
            ? (
                label: 'Cerca entro $widerRadius km',
                icon: AppIcons.place,
                onTap: () => _setRadius(widerRadius),
              )
            : !allStatuses
            ? (
                label: 'Mostra tutti gli stati',
                icon: AppIcons.filter,
                onTap: () => _setStatusGroups(ReportStatusGroup.values.toSet()),
              )
            : (
                label: 'Segnala un rifiuto',
                icon: AppIcons.addPlace,
                onTap: () => context.push(AppRoutes.segnala),
              );
        final emptyMessage = userPos == null
            ? 'Nessuna segnalazione con questi filtri.'
            : allStatuses
            ? 'Nessuna segnalazione entro $_radiusKm km.\n'
                  'Prova ad allargare il raggio.'
            : 'Nessuna segnalazione entro $_radiusKm km con questi filtri.\n'
                  'Prova ad allargare il raggio o a scegliere altri stati.';

        // Il clustering dipende dallo zoom corrente (distanza in pixel),
        // quindi va ricalcolato quando cambia la lista segnalazioni — non
        // durante il build, ma dopo il frame, per non innescare un
        // setState mentre si sta già costruendo l'albero dei widget.
        final signature = reports
            .map((r) => '${r.id}:${r.status}:${r.lat}:${r.lng}')
            .join('|');
        if (signature != _lastMarkersSignature) {
          _lastMarkersSignature = signature;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _recomputeMarkers(reports);
          });
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final topInset = MediaQuery.of(context).padding.top;
            // Il pannello copre la parte bassa della mappa; i suoi angoli
            // arrotondati lasciano intravedere la mappa sotto.
            final panelHeight = constraints.maxHeight * 0.5;
            const panelOverlap = 28.0;
            final headerBottom = topInset + 12 + 56;

            return Stack(
              children: [
                Positioned.fill(
                  bottom: panelHeight - panelOverlap,
                  child: _mapMountReady
                      ? GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _initialTarget!,
                            zoom: _userPosition == null ? 5.5 : 13,
                          ),
                          // Il centro e i bordi della mappa tengono conto
                          // dell'header sopra e degli angoli del pannello.
                          padding: EdgeInsets.only(
                            top: headerBottom,
                            bottom: panelOverlap,
                          ),
                          markers: _displayMarkers,
                          circles: {
                            if (userPos != null)
                              Circle(
                                circleId: const CircleId('search_radius'),
                                center: userPos,
                                radius: _radiusKm * 1000,
                                strokeWidth: 2,
                                strokeColor: AppColors.greenBrand.withAlpha(
                                  140,
                                ),
                                fillColor: AppColors.mint.withAlpha(18),
                              ),
                          },
                          mapType: _mapType,
                          style: _mapType == MapType.normal
                              ? mapStyleJson
                              : null,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                          // Sul web Google aggiunge le frecce per spostare la mappa.
                          webCameraControlEnabled: false,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          compassEnabled: false,
                          onCameraIdle: () => _recomputeMarkers(_lastReports),
                          onMapCreated: (c) {
                            _mapController = c;
                            WidgetsBinding.instance.addPostFrameCallback((
                              _,
                            ) async {
                              await Future<void>.delayed(
                                const Duration(milliseconds: 50),
                              );
                              if (!mounted) return;
                              // Con la posizione si inquadra il raggio
                              // di ricerca (anche tornando sulla tab),
                              // senza si inquadrano le segnalazioni.
                              if (_userPosition != null) {
                                await _fitRadius();
                              } else if (reports.isNotEmpty) {
                                await _fitReports(reports);
                              }
                              if (mounted && reports.isNotEmpty) {
                                await _recomputeMarkers(reports);
                              }
                            });
                          },
                        )
                      : const ColoredBox(color: AppColors.surfaceWarm),
                ),

                // Sfumatura crema sotto l'header: il titolo resta leggibile
                // sopra qualsiasi zona della mappa.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: headerBottom + 40,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.3, 1],
                          colors: [
                            AppColors.bgAlt,
                            AppColors.bgAlt.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: topInset + 12,
                  child: TabHeader(
                    title: 'Mappa',
                    actions: [
                      PointsPill(onTap: () => context.go(AppRoutes.classifica)),
                      const NotificationsBell(),
                    ],
                  ),
                ),

                // Livelli e "centra su di me", sul bordo destro sopra il
                // pannello.
                Positioned(
                  right: 16,
                  bottom: panelHeight + 12,
                  child: Column(
                    children: [
                      HeaderCircleButton(
                        icon: AppIcons.layers,
                        tooltip: _mapType == MapType.normal
                            ? 'Vista satellite'
                            : 'Vista mappa',
                        onPressed: _toggleMapType,
                      ),
                      const SizedBox(height: 10),
                      _resolvingGps
                          ? Container(
                              width: 48,
                              height: 48,
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            )
                          : HeaderCircleButton(
                              icon: AppIcons.myLocation,
                              tooltip: 'Centra sulla mia posizione',
                              onPressed: _goToCurrentGpsPosition,
                            ),
                    ],
                  ),
                ),

                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: panelHeight,
                  child: _ReportListPanel(
                    reports: reports,
                    title: userPos == null
                        ? 'Segnalazioni recenti'
                        : 'Vicino a te',
                    subtitle: subtitle,
                    emptyMessage: emptyMessage,
                    emptyAction: emptyAction,
                    filters: _ReportFiltersBar(
                      radiusKm: _radiusKm,
                      radiusEnabled: userPos != null,
                      statusGroups: _statusGroups,
                      counts: isStreamLoading ? const {} : counts,
                      onRadiusChanged: _setRadius,
                      onStatusChanged: _setStatusGroups,
                    ),
                    toClean: isStreamLoading
                        ? 0
                        : counts[ReportStatusGroup.daPulire] ?? 0,
                    onReportTap: _openReportDetails,
                    userPosition: userPos,
                    isLoading: isStreamLoading,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── Pannello "Vicino a te" ─────────────────────────────────────────────────

class _ReportListPanel extends StatelessWidget {
  const _ReportListPanel({
    required this.reports,
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.emptyAction,
    required this.filters,
    required this.toClean,
    required this.onReportTap,
    this.userPosition,
    this.isLoading = false,
  });

  final List<TrashpotReport> reports;
  final String title;
  final String subtitle;
  final String emptyMessage;
  final ({String label, IconData icon, VoidCallback onTap}) emptyAction;
  final Widget filters;

  /// Segnalazioni "da pulire" nella lista: se ce ne sono, in cima compare
  /// l'invito con i punti che valgono.
  final int toClean;
  final void Function(String reportId) onReportTap;
  final LatLng? userPosition;
  final bool isLoading;

  String? _distanceOf(TrashpotReport r) {
    final p = userPosition;
    if (p == null) return null;
    return distanceLabel(haversineKm(p.latitude, p.longitude, r.lat, r.lng));
  }

  void _showAllReports(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.greenLight,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 1,
        minChildSize: 0.5,
        maxChildSize: 1,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tutte le segnalazioni',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chiudi',
                    icon: const Icon(AppIcons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: reports.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final r = reports[i];
                  return ReportCard(
                    report: r,
                    distance: _distanceOf(r),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onReportTap(r.id);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(31),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            letterSpacing: -0.25,
                          ),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (reports.isNotEmpty)
                  TextButton(
                    onPressed: () => _showAllReports(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: 12, right: 4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Vedi tutte'),
                        SizedBox(width: 2),
                        Icon(AppIcons.chevronRight, size: 18),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          filters,
          const SizedBox(height: 4),
          Expanded(
            child: isLoading
                ? const SkeletonList(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 96),
                  )
                : reports.isEmpty
                ? StateMessage(
                    icon: AppIcons.place,
                    title: 'Niente da queste parti',
                    message: emptyMessage,
                    actionLabel: emptyAction.label,
                    actionIcon: emptyAction.icon,
                    onAction: emptyAction.onTap,
                    // Spazio per il pulsante "Segnala" sopra il pannello.
                    padding: const EdgeInsets.fromLTRB(32, 12, 32, 96),
                  )
                : ListView.separated(
                    // Spazio in fondo per il pulsante "Segnala".
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
                    itemCount: reports.length + (toClean > 0 ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      if (toClean > 0 && i == 0) {
                        return _CleanupNudge(count: toClean);
                      }
                      final r = reports[i - (toClean > 0 ? 1 : 0)];
                      return ReportCard(
                        report: r,
                        distance: _distanceOf(r),
                        onTap: () => onReportTap(r.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// "5 punti da pulire qui vicino": ricorda quanto valgono le pulizie.
class _CleanupNudge extends StatelessWidget {
  const _CleanupNudge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final title = count == 1
        ? '1 punto da pulire qui vicino.'
        : '$count punti da pulire qui vicino.';
    return Semantics(
      label:
          '$title Ogni pulizia vale $pointsPerCleanup punti, '
          'in tutto ${count * pointsPerCleanup}.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.forest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.yellow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                AppIcons.cleanFilled,
                size: 22,
                color: AppColors.onYellow,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    height: 19 / 14,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(
                      text: '$title\n',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const TextSpan(
                      text: 'Ogni pulizia vale $pointsPerCleanup punti.',
                      style: TextStyle(color: AppColors.mintText),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '+${count * pointsPerCleanup}',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.yellow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Filtri (raggio + stato) ────────────────────────────────────────────────

class _ReportFiltersBar extends StatelessWidget {
  const _ReportFiltersBar({
    required this.radiusKm,
    required this.radiusEnabled,
    required this.statusGroups,
    required this.counts,
    required this.onRadiusChanged,
    required this.onStatusChanged,
  });

  final int radiusKm;
  final bool radiusEnabled;
  final Set<ReportStatusGroup> statusGroups;

  /// Quante segnalazioni per gruppo: solo per i gruppi letti da Firestore
  /// (quelli esclusi dal filtro non si conoscono).
  final Map<ReportStatusGroup, int> counts;
  final ValueChanged<int> onRadiusChanged;
  final ValueChanged<Set<ReportStatusGroup>> onStatusChanged;

  bool get _all => statusGroups.length == ReportStatusGroup.values.length;

  String get _statusLabel {
    if (_all) return 'Tutti gli stati';
    final selected = ReportStatusGroup.values.where(statusGroups.contains);
    return selected.length == 1
        ? selected.first.label
        : '${selected.length} stati';
  }

  /// Aggiunge o toglie uno stato; togliendo l'ultimo si torna a "tutti".
  void _toggle(ReportStatusGroup group) {
    HapticFeedback.selectionClick();
    final next = {...statusGroups};
    if (!next.remove(group)) next.add(group);
    onStatusChanged(next.isEmpty ? ReportStatusGroup.values.toSet() : next);
  }

  @override
  Widget build(BuildContext context) {
    // Due menu a tendina: stanno sempre in una riga, anche con il testo
    // ingrandito, e nessuno stato resta nascosto fuori dallo schermo.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          PopupMenuButton<int>(
            enabled: radiusEnabled,
            tooltip: 'Raggio di ricerca',
            initialValue: radiusKm,
            onSelected: onRadiusChanged,
            itemBuilder: (_) => [
              for (final km in reportRadiusOptionsKm)
                CheckedPopupMenuItem(
                  value: km,
                  checked: km == radiusKm,
                  child: Text('Entro $km km'),
                ),
            ],
            // Il tap lo gestisce il PopupMenuButton, la pillola è solo aspetto.
            child: IgnorePointer(
              child: _DropdownPill(
                icon: AppIcons.radius,
                label: radiusEnabled ? '$radiusKm km' : 'Raggio',
                semanticsLabel: 'Raggio di ricerca',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: MenuAnchor(
              alignmentOffset: const Offset(0, 4),
              style: MenuStyle(
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              menuChildren: [
                for (final group in ReportStatusGroup.values)
                  CheckboxMenuButton(
                    value: statusGroups.contains(group),
                    // Resta aperto: si possono scegliere più stati di fila.
                    closeOnActivate: false,
                    onChanged: (_) => _toggle(group),
                    trailingIcon: counts[group] == null
                        ? null
                        : Text(
                            '${counts[group]}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _groupColor(group),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(group.label),
                      ],
                    ),
                  ),
                const Divider(height: 8),
                MenuItemButton(
                  onPressed: _all
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onStatusChanged(ReportStatusGroup.values.toSet());
                        },
                  leadingIcon: const Icon(AppIcons.check, size: 18),
                  child: const Text('Mostra tutti'),
                ),
              ],
              builder: (context, controller, _) => Semantics(
                button: true,
                label: 'Filtra per stato: $_statusLabel',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                  child: _DropdownPill(
                    icon: AppIcons.filter,
                    label: _statusLabel,
                    highlighted: !_all,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _groupColor(ReportStatusGroup group) => switch (group) {
  ReportStatusGroup.daPulire => AppColors.redPin,
  ReportStatusGroup.inCorso => AppColors.amberDot,
  ReportStatusGroup.evento => AppColors.bluePin,
  ReportStatusGroup.pulite => AppColors.greenPin,
};

/// Pillola dei due menu a tendina: bianca, verde piena quando il filtro non
/// è quello predefinito.
class _DropdownPill extends StatelessWidget {
  const _DropdownPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
    this.semanticsLabel,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : AppColors.greenDark;
    return Semantics(
      button: true,
      label: semanticsLabel == null ? null : '$semanticsLabel: $label',
      excludeSemantics: semanticsLabel != null,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 12, right: 10),
        decoration: BoxDecoration(
          color: highlighted ? AppColors.greenBrand : Colors.white,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(AppIcons.dropdown, size: 16, color: fg),
          ],
        ),
      ),
    );
  }
}
