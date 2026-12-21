import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../repositories/leaderboard_repository.dart';
import '../repositories/report_repository.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/install_prompt.dart';
import '../services/media_picker_service.dart';
import '../services/photo_upload_service.dart';
import '../state/app_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/app_button.dart';
import '../widgets/image_source_bottom_sheet.dart';
import '../widgets/install_banner.dart';
import '../widgets/menu_card.dart';
import '../widgets/tab_header.dart';
import '../widgets/user_avatar.dart';

class ProfiloScreen extends StatefulWidget {
  const ProfiloScreen({
    super.key,
    this.authService,
    this.reportRepository,
    this.leaderboardRepository,
  });

  // Sostituibili nei test; di default i servizi Firebase.
  final AuthService? authService;
  final ReportRepository? reportRepository;
  final LeaderboardRepository? leaderboardRepository;

  @override
  State<ProfiloScreen> createState() => _ProfiloScreenState();
}

class _ProfiloScreenState extends State<ProfiloScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  late final ReportRepository _reportRepository =
      widget.reportRepository ?? FirestoreReportRepository();
  late final LeaderboardRepository _leaderboardRepository =
      widget.leaderboardRepository ?? FirestoreLeaderboardRepository();
  final _mediaPickerService = MediaPickerService();
  final _photoUploadService = PhotoUploadService();
  Future<_ProfileStats>? _statsFuture;

  String? _loadedStatsForUid;

  void _maybeLoadStats(String uid) {
    if (_loadedStatsForUid == uid) return;
    _loadedStatsForUid = uid;
    setState(() {
      _statsFuture = Future.wait([
        _reportRepository.countByUser(uid),
        _leaderboardRepository.fetchUserPoints(uid),
        _reportRepository.countCleanedBy(uid),
      ]).then((r) => (reports: r[0], points: r[1], cleanups: r[2]));
    });
  }

  Future<void> _logout() async {
    try {
      await _authService.signOut();
      if (!mounted) return;
      AppSessionScope.of(context).publishInfo(context.l10n.profileLogoutDone);
    } catch (e) {
      if (!mounted) return;
      AppSessionScope.of(
        context,
      ).publishError(e, fallback: context.l10n.profileLogoutFailed);
    }
  }

  bool _uploadingPhoto = false;

  /// Cambia la foto profilo (visibile solo a te, nel Profilo).
  Future<void> _changePhoto() async {
    final session = AppSessionScope.of(context);
    final uid = session.currentUserId;
    if (uid == null || _uploadingPhoto) return;
    final source = await showImageSourceBottomSheet(context);
    if (source == null || !mounted) return;
    final path = await _mediaPickerService.pickImagePath(source);
    if (path == null || !mounted) return;
    setState(() => _uploadingPhoto = true);
    try {
      final url = await _photoUploadService.uploadProfilePhoto(
        localPath: path,
        ownerId: uid,
      );
      await _authService.updateProfile(photoURL: url);
      session.refreshCurrentUser();
      if (!mounted) return;
      session.publishInfo(context.l10n.profilePhotoUpdated);
    } catch (e) {
      if (!mounted) return;
      session.publishError(e, fallback: context.l10n.profilePhotoNotUpdated);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AppSessionScope.watch(context);
    final l10n = context.l10n;
    final firebaseReady = session.firebaseReady;
    final userId = session.currentUserId;
    final user = session.currentUser;
    final username = session.username?.trim();
    final name = username != null && username.isNotEmpty
        ? username
        : (userId != null ? l10n.profileUser : l10n.profileGuest);
    final topInset = MediaQuery.of(context).padding.top;

    if (userId != null) _maybeLoadStats(userId);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            // Fascia verde chiaro dietro header e avatar; la card sotto ci
            // sale sopra a metà.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: topInset + 222,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TabHeader(
                    title: l10n.profileTitle,
                    actions: [
                      HeaderCircleButton(
                        icon: AppIcons.settings,
                        tooltip: l10n.profileSettings,
                        onPressed: () => context.push(AppRoutes.impostazioni),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _ProfileAvatar(
                        name: name,
                        seed: userId ?? 'guest',
                        photoUrl: user?.photoURL,
                        uploading: _uploadingPhoto,
                        onChange: userId == null ? null : _changePhoto,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 26,
                                height: 32 / 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (user?.email != null)
                              Text(
                                user!.email!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 18 / 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            if (user?.emailVerified == true ||
                                (user != null && session.isAdmin)) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (user?.emailVerified == true)
                                    _ProfileBadge(
                                      icon: AppIcons.check,
                                      label: l10n.profileEmailVerified,
                                      bg: AppColors.greenBrand,
                                      fg: Colors.white,
                                    ),
                                  if (session.isAdmin)
                                    _ProfileBadge(
                                      icon: AppIcons.admin,
                                      label: session.isSuperadmin
                                          ? l10n.profileSuperadminBadge
                                          : l10n.profileAdminBadge,
                                      bg: AppColors.purple,
                                      fg: Colors.white,
                                    ),
                                ],
                              ),
                            ],
                            if (user == null)
                              Text(
                                firebaseReady
                                    ? l10n.profileSignInHint
                                    : l10n.profileFirebaseOff,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (user != null && _statsFuture != null)
                    FutureBuilder<_ProfileStats>(
                      future: _statsFuture,
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return _StatsError(
                            onRetry: () => setState(() {
                              _loadedStatsForUid = null;
                              _maybeLoadStats(userId!);
                            }),
                          );
                        }
                        final stats = snap.data;
                        if (stats == null) {
                          return const SizedBox(
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final allDone = stats.reports > 0 && stats.cleanups > 0;
                        return allDone
                            ? _StatsCard(stats: stats)
                            : _FirstStepsCard(
                                stats: stats,
                                emailVerified: user.emailVerified,
                                onReport: () => context.push(AppRoutes.segnala),
                              );
                      },
                    ),
                  const SizedBox(height: 16),
                  MenuCard(
                    children: [
                      if (firebaseReady && userId != null)
                        MenuTile(
                          icon: AppIcons.myReports,
                          label: l10n.profileMyReports,
                          bg: AppColors.greenLight,
                          fg: AppColors.greenDark,
                          onTap: () => context.push(AppRoutes.mieSegnalazioni),
                        ),
                      if (firebaseReady && userId != null && session.isAdmin)
                        MenuTile(
                          icon: AppIcons.admin,
                          label: l10n.profileAdmin,
                          bg: AppColors.purpleLight,
                          fg: AppColors.purpleDark,
                          onTap: () => context.push(AppRoutes.amministrazione),
                        ),
                      // Solo nel browser del telefono, finché non è installata.
                      ValueListenableBuilder(
                        valueListenable: InstallPrompt.instance.mode,
                        builder: (context, mode, _) => mode.canInstall
                            ? MenuTile(
                                icon: AppIcons.install,
                                label: l10n.profileInstallApp,
                                subtitle: l10n.profileInstallAppSubtitle,
                                bg: AppColors.greenLight,
                                fg: AppColors.greenDark,
                                onTap: () => installApp(context),
                              )
                            : const SizedBox.shrink(),
                      ),
                      MenuTile(
                        icon: AppIcons.help,
                        label: l10n.profileHelp,
                        bg: AppColors.purpleLight,
                        fg: AppColors.purpleDark,
                        onTap: () => context.push(AppRoutes.aiutoFeedback),
                      ),
                      if (firebaseReady && userId != null)
                        MenuTile(
                          icon: AppIcons.logout,
                          label: l10n.profileLogout,
                          bg: AppColors.yellowLight,
                          fg: AppColors.yellowText,
                          onTap: _logout,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _ProfileStats = ({int reports, int points, int cleanups});

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.name,
    required this.seed,
    required this.photoUrl,
    required this.uploading,
    required this.onChange,
  });

  final String name;
  final String seed;
  final String? photoUrl;
  final bool uploading;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 4,
            top: 4,
            child: photoUrl != null
                ? Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.white, spreadRadius: 4),
                      ],
                      image: DecorationImage(
                        image: CachedNetworkImageProvider(photoUrl!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                : UserAvatar(
                    name: name,
                    seed: seed,
                    size: 80,
                    ring: (color: Colors.white, width: 4),
                  ),
          ),
          if (onChange != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                button: true,
                label: context.l10n.profileChangePhoto,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: uploading ? null : onChange,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.greenBrand,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.greenLight, width: 3),
                    ),
                    child: uploading
                        ? const Padding(
                            padding: EdgeInsets.all(6),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            AppIcons.camera,
                            size: 15,
                            color: Colors.white,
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

/// "Inizia a fare la differenza": i primi passi finché non sono tutti fatti.
class _FirstStepsCard extends StatelessWidget {
  const _FirstStepsCard({
    required this.stats,
    required this.emailVerified,
    required this.onReport,
  });

  final _ProfileStats stats;
  final bool emailVerified;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          // Tessera staccata dai bordi: a filo dell'angolo, il bianco si
          // confondeva con lo sfondo della pagina e la card sembrava aperta.
          Positioned(
            right: 12,
            top: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 88,
                height: 88,
                color: const Color(0xFFFDFDFB),
                padding: const EdgeInsets.all(4),
                child: SvgPicture.asset(
                  'assets/onboarding/segnala.svg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 100),
                  child: Text(
                    l10n.profileFirstStepsTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 26 / 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: 4,
                    bottom: 14,
                    right: 100,
                  ),
                  child: Text(
                    l10n.profileFirstStepsSubtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 18 / 13,
                      color: AppColors.mintText,
                    ),
                  ),
                ),
                _StepRow(
                  done: emailVerified,
                  title: l10n.profileStepVerifyEmail,
                  subtitle: emailVerified
                      ? l10n.profileStepAccountActive
                      : l10n.profileStepOpenLink,
                ),
                const SizedBox(height: 6),
                _StepRow(
                  done: stats.reports > 0,
                  title: l10n.profileStepFirstReport,
                  subtitle: l10n.profileStepFirstReportSubtitle,
                  points: pointsPerReport,
                ),
                const SizedBox(height: 6),
                _StepRow(
                  done: stats.cleanups > 0,
                  title: l10n.profileStepFirstCleanup,
                  subtitle: l10n.profileStepFirstCleanupSubtitle,
                  points: pointsPerCleanup,
                ),
                if (stats.reports == 0) ...[
                  const SizedBox(height: 14),
                  AppButton(
                    label: l10n.profileReportNow,
                    icon: AppIcons.addPlace,
                    height: 52,
                    onPressed: onReport,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.done,
    required this.title,
    required this.subtitle,
    this.points,
  });

  final bool done;
  final String title;
  final String subtitle;
  final int? points;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: done
          ? context.l10n.profileStepDoneSemantics(title)
          : context.l10n.profileStepTodoSemantics(title),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: done ? AppColors.greenLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            done
                ? Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.greenBrand,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.check,
                      size: 16,
                      color: Colors.white,
                    ),
                  )
                : Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.mintBorder, width: 2),
                    ),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      height: 19 / 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary.withAlpha(done ? 153 : 255),
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (done)
              Text(
                context.l10n.profileStepDone,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.greenDark,
                ),
              )
            else if (points != null)
              Container(
                height: 22,
                padding: const EdgeInsets.only(left: 6, right: 8),
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      AppIcons.starFilled,
                      size: 12,
                      color: AppColors.onYellow,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      context.l10n.profilePointsBadge(points!),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onYellow,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// I tuoi numeri, quando i primi passi sono completati.
class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final _ProfileStats stats;

  @override
  Widget build(BuildContext context) {
    Widget tile(int value, String label) => Expanded(
      child: Semantics(
        label: '$value $label',
        excludeSemantics: true,
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.mintText,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.profileContribution,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              tile(
                stats.reports,
                context.l10n.profileStatReports(stats.reports),
              ),
              tile(
                stats.cleanups,
                context.l10n.profileStatCleanups(stats.cleanups),
              ),
              tile(stats.points, context.l10n.profileStatPoints),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsError extends StatelessWidget {
  const _StatsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(AppIcons.error, size: 16, color: AppColors.redText),
        const SizedBox(width: 6),
        Text(
          context.l10n.profileStatsUnavailable,
          style: const TextStyle(fontSize: 13, color: AppColors.redText),
        ),
        TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
      ],
    );
  }
}

/// Etichetta tonda sotto l'email: "Email verificata", "Admin".
class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Altezza minima, non fissa: con il testo ingrandito deve poter crescere.
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
