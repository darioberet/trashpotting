import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'l10n/l10n.dart';
import 'routes.dart';
import 'screens/aiuto_feedback_screen.dart';
import 'screens/debug_firebase_screen.dart';
import 'screens/email_verification_screen.dart';
import 'screens/impostazioni_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/mie_segnalazioni_screen.dart';
import 'screens/segnala_screen.dart';
import 'screens/admin_trashpot_screen.dart';
import 'screens/admin_registro_screen.dart';
import 'screens/admin_utenti_screen.dart';
import 'screens/amministrazione_screen.dart';
import 'screens/approvazioni_screen.dart';
import 'screens/moderazione_screen.dart';
import 'screens/notifiche_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/report_detail_screen.dart';
import 'services/auth_service.dart';
import 'services/push_service.dart';
import 'state/app_session.dart';
import 'state/theme_controller.dart';
import 'state/locale_controller.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/compact_text_scaler.dart';
import 'widgets/blocked_gate.dart';
import 'widgets/location_gate.dart';
import 'widgets/phone_frame.dart';
import 'theme/app_icons.dart';

class TrashpottingApp extends StatefulWidget {
  const TrashpottingApp({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
    this.initialLink,
  });

  final bool firebaseReady;
  final Object? firebaseError;

  /// Pagina aperta da un link all'avvio (web), es. `/app/report/<id>`.
  final String? initialLink;

  @override
  State<TrashpottingApp> createState() => _TrashpottingAppState();
}

class _TrashpottingAppState extends State<TrashpottingApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final AppSession _session;
  late final GoRouter _router;
  final _themeController = ThemeController();
  final _localeController = LocaleController();
  int _lastMessageToken = -1;

  /// Link a una segnalazione aperto senza aver fatto l'accesso (es. un
  /// trashpot condiviso a un amico): ci si arriva alla fine di login o
  /// registrazione, verifica email e onboarding, invece che sulla Mappa.
  String? _pendingLocation;

  @override
  void initState() {
    super.initState();
    _session = AppSession(
      firebaseReady: widget.firebaseReady,
      firebaseError: widget.firebaseError,
    );
    _session.addListener(_onSessionChanged);
    _themeController.addListener(_onThemeChanged);
    _themeController.load();
    _localeController.addListener(_onThemeChanged);
    _localeController.load();
    // Link aperto senza accesso: ci si arriva dopo il login.
    if (_session.currentUserId == null) _pendingLocation = widget.initialLink;
    _router = GoRouter(
      // Utente già loggato all'avvio: si parte dalla Mappa (il redirect lo
      // porta a verifica email o onboarding se servono).
      initialLocation: _session.currentUserId != null
          ? widget.initialLink ?? AppRoutes.mappa
          : AppRoutes.login,
      refreshListenable: _session,
      // Solo tracking automatico delle schermate per ora, nessun evento
      // custom (a differenza di Crashlytics, Analytics supporta anche web).
      observers: [
        if (widget.firebaseReady)
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      redirect: (context, state) {
        final location = state.matchedLocation;
        final isAuthRoute =
            location == AppRoutes.login || location == AppRoutes.register;
        final isVerifyRoute = location == AppRoutes.emailVerification;
        final isOnboardingRoute = location == AppRoutes.onboarding;
        final isPublicRoute =
            isAuthRoute || isVerifyRoute || location == AppRoutes.debugFirebase;
        final isSignedIn = _session.currentUserId != null;
        final emailVerified = _session.emailVerified;
        final onboarded = _session.onboardingComplete;

        if (!isSignedIn && !isPublicRoute) {
          if (location.startsWith('${AppRoutes.reportDetail}/')) {
            _pendingLocation = state.uri.toString();
          }
          return AppRoutes.login;
        }
        // Durante login e registrazione è la schermata stessa a navigare,
        // dopo aver letto da Firestore il flag di onboarding. Redirigere qui
        // userebbe il valore ottimistico (true) e mostrerebbe per un istante
        // la Mappa, che chiede subito il permesso di posizione, prima
        // dell'onboarding. All'avvio con utente già loggato ci pensa
        // initialLocation.
        if (isSignedIn && isAuthRoute) return null;
        if (isSignedIn && !emailVerified && !isVerifyRoute) {
          return AppRoutes.emailVerification;
        }
        // Account nuovo non ancora onboardato: forza il flusso di
        // benvenuto/profilo prima di lasciarlo entrare nell'app.
        if (isSignedIn && emailVerified && !onboarded && !isOnboardingRoute) {
          return AppRoutes.onboarding;
        }
        // Onboarding già completato: niente replay se torna indietro.
        if (isSignedIn && emailVerified && onboarded && isOnboardingRoute) {
          final target = _pendingLocation ?? AppRoutes.mappa;
          _pendingLocation = null;
          return target;
        }
        // Login, registrazione e onboarding finiscono tutti sulla Mappa: se
        // c'era un link in sospeso si va lì.
        final pending = _pendingLocation;
        if (isSignedIn &&
            emailVerified &&
            onboarded &&
            pending != null &&
            location == AppRoutes.mappa) {
          _pendingLocation = null;
          return pending;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.emailVerification,
          builder: (context, state) => EmailVerificationScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.mappa,
          builder: (context, state) => const MainShell(initialIndex: 0),
        ),
        GoRoute(
          path: AppRoutes.segnala,
          builder: (context, state) => SegnalaPage(),
        ),
        GoRoute(
          path: AppRoutes.classifica,
          builder: (context, state) => const MainShell(initialIndex: 1),
        ),
        GoRoute(
          path: AppRoutes.profilo,
          builder: (context, state) => const MainShell(initialIndex: 2),
        ),
        GoRoute(
          path: AppRoutes.notifiche,
          builder: (context, state) => NotificheScreen(),
        ),
        GoRoute(
          path: '${AppRoutes.reportDetail}/:id',
          builder: (context, state) =>
              ReportDetailScreen(reportId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.debugFirebase,
          builder: (context, state) => DebugFirebaseScreen(),
        ),
        GoRoute(
          path: AppRoutes.impostazioni,
          builder: (context, state) => const ImpostazioniScreen(),
        ),
        GoRoute(
          path: AppRoutes.mieSegnalazioni,
          builder: (context, state) => MieSegnalazioniScreen(),
        ),
        GoRoute(
          path: AppRoutes.aiutoFeedback,
          builder: (context, state) => const AiutoFeedbackScreen(),
        ),
        // Solo admin: chi non lo è torna al Profilo (le regole Firestore e la
        // Cloud Function reviewReport rifiuterebbero comunque).
        GoRoute(
          path: AppRoutes.amministrazione,
          redirect: (context, state) =>
              _session.isAdmin ? null : AppRoutes.profilo,
          builder: (context, state) => AmministrazioneScreen(),
        ),
        GoRoute(
          path: AppRoutes.approvazioni,
          redirect: (context, state) =>
              _session.isAdmin ? null : AppRoutes.profilo,
          builder: (context, state) => ApprovazioniScreen(),
        ),
        GoRoute(
          path: AppRoutes.adminTrashpot,
          redirect: (context, state) =>
              _session.isAdmin ? null : AppRoutes.profilo,
          builder: (context, state) => AdminTrashpotScreen(),
        ),
        GoRoute(
          path: AppRoutes.adminUtenti,
          redirect: (context, state) =>
              _session.isAdmin ? null : AppRoutes.profilo,
          builder: (context, state) => AdminUtentiScreen(),
        ),
        GoRoute(
          path: AppRoutes.adminRegistro,
          redirect: (context, state) =>
              _session.isSuperadmin ? null : AppRoutes.profilo,
          builder: (context, state) => AdminRegistroScreen(),
        ),
        GoRoute(
          path: AppRoutes.moderazione,
          // Solo admin: chi non lo è torna al Profilo (le regole Firestore
          // impedirebbero comunque di leggere la coda).
          redirect: (context, state) =>
              _session.isAdmin ? null : AppRoutes.profilo,
          builder: (context, state) => ModerazioneScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.linkBroken, size: 56),
                const SizedBox(height: 16),
                Text(
                  context.l10n.authPageNotFound,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  state.matchedLocation,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.mappa),
                  child: Text(context.l10n.authGoToMap),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant TrashpottingApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.firebaseReady != oldWidget.firebaseReady ||
        widget.firebaseError != oldWidget.firebaseError) {
      _session.updateFirebaseState(
        ready: widget.firebaseReady,
        error: widget.firebaseError,
      );
    }
  }

  void _onSessionChanged() {
    _syncPush();
    final message = _session.message;
    if (message == null || message.token == _lastMessageToken) return;
    _lastMessageToken = message.token;
    _messengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message.text),
          backgroundColor: message.isError
              ? AppColors.redPin
              : AppColors.greenDark,
        ),
      );
  }

  /// Registra il dispositivo per le notifiche quando l'utente è davvero
  /// dentro l'app: dopo verifica email e onboarding, così il permesso di
  /// Android non compare sopra l'onboarding.
  void _syncPush() {
    final uid = _session.currentUserId;
    if (!_session.firebaseReady ||
        uid == null ||
        !_session.emailVerified ||
        !_session.onboardingComplete ||
        _session.blocked) {
      return;
    }
    final push = PushService.instance;
    push.onOpenReport = (id) {
      _router.push('${AppRoutes.reportDetail}/$id');
    };
    push.onForegroundMessage = (title, body) {
      _session.publishInfo(body.isEmpty ? title : '$title\n$body');
    };
    if (kIsWeb) {
      // Web: per ora notifiche solo per gli admin, attivate a mano da
      // Amministrazione. Qui si riaggancia il dispositivo se il permesso
      // c'è già, senza chiederlo.
      if (_session.isAdmin) unawaited(push.register(uid, ask: false));
      return;
    }
    unawaited(push.register(uid));
  }

  void _onThemeChanged() => setState(() {});

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _session.dispose();
    _themeController.removeListener(_onThemeChanged);
    _localeController.removeListener(_onThemeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSessionScope(
      session: _session,
      child: ThemeControllerScope(
        controller: _themeController,
        child: LocaleControllerScope(
          controller: _localeController,
          child: MaterialApp.router(
            title: 'Trashpotting',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: _messengerKey,
            routerConfig: _router,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: kDarkThemeEnabled
                ? _themeController.mode
                : ThemeMode.light,
            // Italiano o inglese: quella scelta in Impostazioni, altrimenti
            // quella del telefono (italiano solo se il telefono è in italiano).
            locale: _localeController.locale,
            supportedLocales: kAppLocales,
            localeListResolutionCallback: (locales, _) => resolveAppLocale(
              locales?.isNotEmpty == true ? locales!.first : null,
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            // Senza GPS l'app non è utilizzabile: il blocco vale solo dopo
            // login, verifica email e onboarding (che chiede già il permesso).
            // Su schermi larghi (web) tutto, dialog compresi, sta in una colonna
            // larga come un telefono: vedi PhoneFrame.
            builder: (context, child) {
              // Lingua attiva anche per i testi fuori dai widget.
              L10n.current = context.l10n;
              // ...e per le notifiche inviate dal server.
              PushService.instance.setLanguage(L10n.languageCode);
              return PhoneFrame(
                child: MediaQuery(
                  // Titoli compressi e testo corrente pieno (CompactTextScaler), sopra la
                  // dimensione scelta nelle impostazioni del telefono.
                  data: MediaQuery.of(context).copyWith(
                    textScaler: CompactTextScaler(
                      MediaQuery.textScalerOf(context),
                    ),
                  ),
                  child: ListenableBuilder(
                    listenable: _session,
                    builder: (context, _) => LocationGate(
                      enabled:
                          _session.firebaseReady &&
                          _session.currentUserId != null &&
                          _session.emailVerified &&
                          _session.onboardingComplete,
                      onSignOut: () => AuthService().signOut(),
                      child: BlockedGate(
                        blocked:
                            _session.currentUserId != null && _session.blocked,
                        onSignOut: () => AuthService().signOut(),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
