import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @authIntro1Title.
  ///
  /// In it, this message translates to:
  /// **'Hai visto dei rifiuti?\nSegnalali in 10 secondi'**
  String get authIntro1Title;

  /// No description provided for @authIntro1Body.
  ///
  /// In it, this message translates to:
  /// **'Una foto, la posizione e il gioco è fatto: la segnalazione compare sulla mappa per tutti.'**
  String get authIntro1Body;

  /// No description provided for @authIntro2Title.
  ///
  /// In it, this message translates to:
  /// **'Ripuliamo insieme'**
  String get authIntro2Title;

  /// No description provided for @authIntro2Body.
  ///
  /// In it, this message translates to:
  /// **'Prendi in carico una zona o organizza una pulizia con le persone vicino a te.'**
  String get authIntro2Body;

  /// No description provided for @authIntro3Title.
  ///
  /// In it, this message translates to:
  /// **'Ogni gesto conta\n(e fa punti)'**
  String get authIntro3Title;

  /// No description provided for @authIntro3Body.
  ///
  /// In it, this message translates to:
  /// **'1 punto per ogni segnalazione, 2 per ogni pulizia completata. Scala la classifica del tuo territorio!'**
  String get authIntro3Body;

  /// No description provided for @authOnboardingSaveError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile completare il profilo.'**
  String get authOnboardingSaveError;

  /// No description provided for @authSkip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get authSkip;

  /// No description provided for @authSkipForNow.
  ///
  /// In it, this message translates to:
  /// **'Salta per ora'**
  String get authSkipForNow;

  /// No description provided for @authLocationTitle.
  ///
  /// In it, this message translates to:
  /// **'Ci serve la tua posizione'**
  String get authLocationTitle;

  /// No description provided for @authLocationBody.
  ///
  /// In it, this message translates to:
  /// **'Per mostrarti i rifiuti vicino a te e registrare dove si trovano quelli che segnali. La usiamo solo mentre usi l\'app, e gli altri utenti non vedono dove sei.'**
  String get authLocationBody;

  /// No description provided for @authModeSelf.
  ///
  /// In it, this message translates to:
  /// **'Me ne occupo io'**
  String get authModeSelf;

  /// No description provided for @authModeGroupEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento di gruppo'**
  String get authModeGroupEvent;

  /// No description provided for @authPointsReport.
  ///
  /// In it, this message translates to:
  /// **'segnalazione'**
  String get authPointsReport;

  /// No description provided for @authPointsCleanup.
  ///
  /// In it, this message translates to:
  /// **'pulizia'**
  String get authPointsCleanup;

  /// No description provided for @authPointsShort.
  ///
  /// In it, this message translates to:
  /// **'pt'**
  String get authPointsShort;

  /// No description provided for @authChangePhoto.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto profilo'**
  String get authChangePhoto;

  /// No description provided for @authAddPhoto.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi foto profilo'**
  String get authAddPhoto;

  /// No description provided for @authProfileTitle.
  ///
  /// In it, this message translates to:
  /// **'Come ti chiamiamo?'**
  String get authProfileTitle;

  /// No description provided for @authProfileBody.
  ///
  /// In it, this message translates to:
  /// **'Scegli un username e, se vuoi, una foto. È quello che vedranno gli altri in classifica. Puoi cambiarli quando vuoi.'**
  String get authProfileBody;

  /// No description provided for @authUsernameLabel.
  ///
  /// In it, this message translates to:
  /// **'Username'**
  String get authUsernameLabel;

  /// No description provided for @authUsernameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Carletto'**
  String get authUsernameHint;

  /// No description provided for @authOnLeaderboard.
  ///
  /// In it, this message translates to:
  /// **'In classifica'**
  String get authOnLeaderboard;

  /// No description provided for @authUserFallback.
  ///
  /// In it, this message translates to:
  /// **'Utente'**
  String get authUserFallback;

  /// No description provided for @authPageOf.
  ///
  /// In it, this message translates to:
  /// **'Pagina {page} di {count}'**
  String authPageOf(int page, int count);

  /// No description provided for @authAllowLocation.
  ///
  /// In it, this message translates to:
  /// **'Consenti la posizione'**
  String get authAllowLocation;

  /// No description provided for @authStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get authStart;

  /// No description provided for @authNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get authNext;

  /// No description provided for @authResetTitle.
  ///
  /// In it, this message translates to:
  /// **'Recupero password'**
  String get authResetTitle;

  /// No description provided for @authResetBody.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la tua email. Riceverai un link per reimpostare la password.'**
  String get authResetBody;

  /// No description provided for @authEmailHint.
  ///
  /// In it, this message translates to:
  /// **'nome@esempio.it'**
  String get authEmailHint;

  /// No description provided for @authResetSent.
  ///
  /// In it, this message translates to:
  /// **'Email di recupero inviata a {email}.'**
  String authResetSent(String email);

  /// No description provided for @authResetFailed.
  ///
  /// In it, this message translates to:
  /// **'Invio email di recupero non riuscito.'**
  String get authResetFailed;

  /// No description provided for @authSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get authSend;

  /// No description provided for @authBackendUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Backend non disponibile: verifica Firebase e riprova.'**
  String get authBackendUnavailable;

  /// No description provided for @authLoginDone.
  ///
  /// In it, this message translates to:
  /// **'Login effettuato.'**
  String get authLoginDone;

  /// No description provided for @authLoginFailed.
  ///
  /// In it, this message translates to:
  /// **'Login non riuscito.'**
  String get authLoginFailed;

  /// No description provided for @authWelcomeBack.
  ///
  /// In it, this message translates to:
  /// **'Bentornato'**
  String get authWelcomeBack;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Accedi per continuare a fare la differenza'**
  String get authLoginSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In it, this message translates to:
  /// **'Mostra password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In it, this message translates to:
  /// **'Nascondi password'**
  String get authHidePassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In it, this message translates to:
  /// **'Password dimenticata?'**
  String get authForgotPassword;

  /// No description provided for @authFirebaseUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Firebase non disponibile. Controlla la configurazione.'**
  String get authFirebaseUnavailable;

  /// No description provided for @authLogIn.
  ///
  /// In it, this message translates to:
  /// **'Accedi'**
  String get authLogIn;

  /// No description provided for @authNoAccount.
  ///
  /// In it, this message translates to:
  /// **'Non hai un account?'**
  String get authNoAccount;

  /// No description provided for @authSignUp.
  ///
  /// In it, this message translates to:
  /// **'Registrati'**
  String get authSignUp;

  /// No description provided for @authAboutLink.
  ///
  /// In it, this message translates to:
  /// **'Cos\'è Trashpotting'**
  String get authAboutLink;

  /// No description provided for @authPrivacyLink.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get authPrivacyLink;

  /// No description provided for @authTermsLink.
  ///
  /// In it, this message translates to:
  /// **'Termini d\'uso'**
  String get authTermsLink;

  /// No description provided for @authHeroReport.
  ///
  /// In it, this message translates to:
  /// **'Segnala'**
  String get authHeroReport;

  /// No description provided for @authHeroClean.
  ///
  /// In it, this message translates to:
  /// **'Pulisci'**
  String get authHeroClean;

  /// No description provided for @authHeroPoints.
  ///
  /// In it, this message translates to:
  /// **'Fai punti'**
  String get authHeroPoints;

  /// No description provided for @authConfirmPassword.
  ///
  /// In it, this message translates to:
  /// **'Conferma password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In it, this message translates to:
  /// **'Le password non coincidono'**
  String get authPasswordsDontMatch;

  /// No description provided for @authRegisterDone.
  ///
  /// In it, this message translates to:
  /// **'Registrazione completata. Controlla la tua email.'**
  String get authRegisterDone;

  /// No description provided for @authRegisterFailed.
  ///
  /// In it, this message translates to:
  /// **'Registrazione non riuscita.'**
  String get authRegisterFailed;

  /// No description provided for @authBackToLogin.
  ///
  /// In it, this message translates to:
  /// **'Torna al login'**
  String get authBackToLogin;

  /// No description provided for @authRegisterHeader.
  ///
  /// In it, this message translates to:
  /// **'Registrazione'**
  String get authRegisterHeader;

  /// No description provided for @authCreateAccount.
  ///
  /// In it, this message translates to:
  /// **'Crea il tuo account'**
  String get authCreateAccount;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Dopo la registrazione dovrai verificare la tua email.'**
  String get authRegisterSubtitle;

  /// No description provided for @authUsernameOptional.
  ///
  /// In it, this message translates to:
  /// **'Username (opzionale)'**
  String get authUsernameOptional;

  /// No description provided for @authTermsRequired.
  ///
  /// In it, this message translates to:
  /// **'Per registrarti devi accettare termini e privacy'**
  String get authTermsRequired;

  /// No description provided for @authRegistering.
  ///
  /// In it, this message translates to:
  /// **'Registrazione in corso…'**
  String get authRegistering;

  /// No description provided for @authHaveAccount.
  ///
  /// In it, this message translates to:
  /// **'Hai già un account?'**
  String get authHaveAccount;

  /// No description provided for @authEveryActionCounts.
  ///
  /// In it, this message translates to:
  /// **'Ogni gesto conta'**
  String get authEveryActionCounts;

  /// No description provided for @authPasswordWeak.
  ///
  /// In it, this message translates to:
  /// **'Password debole'**
  String get authPasswordWeak;

  /// No description provided for @authPasswordFair.
  ///
  /// In it, this message translates to:
  /// **'Password discreta'**
  String get authPasswordFair;

  /// No description provided for @authPasswordGood.
  ///
  /// In it, this message translates to:
  /// **'Password buona'**
  String get authPasswordGood;

  /// No description provided for @authPasswordGreat.
  ///
  /// In it, this message translates to:
  /// **'Password ottima'**
  String get authPasswordGreat;

  /// No description provided for @authTermsPrefix.
  ///
  /// In it, this message translates to:
  /// **'Ho almeno 14 anni, ho letto e accetto i '**
  String get authTermsPrefix;

  /// No description provided for @authTermsAnd.
  ///
  /// In it, this message translates to:
  /// **' e l\''**
  String get authTermsAnd;

  /// No description provided for @authPrivacyPolicyLink.
  ///
  /// In it, this message translates to:
  /// **'Informativa privacy'**
  String get authPrivacyPolicyLink;

  /// No description provided for @authTermsSuffix.
  ///
  /// In it, this message translates to:
  /// **'.'**
  String get authTermsSuffix;

  /// No description provided for @authEmailNotVerifiedYet.
  ///
  /// In it, this message translates to:
  /// **'Email non ancora verificata.'**
  String get authEmailNotVerifiedYet;

  /// No description provided for @authVerificationResent.
  ///
  /// In it, this message translates to:
  /// **'Email di verifica inviata di nuovo.'**
  String get authVerificationResent;

  /// No description provided for @authVerificationSendFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile inviare l\'email di verifica.'**
  String get authVerificationSendFailed;

  /// No description provided for @authLastStep.
  ///
  /// In it, this message translates to:
  /// **'Ultimo passo'**
  String get authLastStep;

  /// No description provided for @authVerifyEmailTitle.
  ///
  /// In it, this message translates to:
  /// **'Verifica la tua email'**
  String get authVerifyEmailTitle;

  /// No description provided for @authVerifyEmailBody.
  ///
  /// In it, this message translates to:
  /// **'Ti abbiamo inviato un link di verifica. Aprilo per attivare il tuo account.'**
  String get authVerifyEmailBody;

  /// No description provided for @authVerifyEmailBodyTo.
  ///
  /// In it, this message translates to:
  /// **'Abbiamo inviato un link di verifica a {email}. Aprilo per attivare il tuo account.'**
  String authVerifyEmailBodyTo(String email);

  /// No description provided for @authVerifyEmailSpamHint.
  ///
  /// In it, this message translates to:
  /// **'Non la trovi? Controlla anche la cartella spam o promozioni.'**
  String get authVerifyEmailSpamHint;

  /// No description provided for @authVerifying.
  ///
  /// In it, this message translates to:
  /// **'Verifica in corso…'**
  String get authVerifying;

  /// No description provided for @authIVerified.
  ///
  /// In it, this message translates to:
  /// **'Ho verificato la mia email'**
  String get authIVerified;

  /// No description provided for @authSending.
  ///
  /// In it, this message translates to:
  /// **'Invio in corso…'**
  String get authSending;

  /// No description provided for @authResendEmail.
  ///
  /// In it, this message translates to:
  /// **'Reinvia email'**
  String get authResendEmail;

  /// No description provided for @authEnterEmail.
  ///
  /// In it, this message translates to:
  /// **'Inserisci email'**
  String get authEnterEmail;

  /// No description provided for @authInvalidEmail.
  ///
  /// In it, this message translates to:
  /// **'Email non valida'**
  String get authInvalidEmail;

  /// No description provided for @authEnterPassword.
  ///
  /// In it, this message translates to:
  /// **'Inserisci password'**
  String get authEnterPassword;

  /// No description provided for @authMin6Chars.
  ///
  /// In it, this message translates to:
  /// **'Minimo 6 caratteri'**
  String get authMin6Chars;

  /// No description provided for @authErrGeneric.
  ///
  /// In it, this message translates to:
  /// **'Si e verificato un errore.'**
  String get authErrGeneric;

  /// No description provided for @authErrWrongCredentials.
  ///
  /// In it, this message translates to:
  /// **'Email o password non corretti.'**
  String get authErrWrongCredentials;

  /// No description provided for @authErrWrongPassword.
  ///
  /// In it, this message translates to:
  /// **'Password errata.'**
  String get authErrWrongPassword;

  /// No description provided for @authErrEmailInUse.
  ///
  /// In it, this message translates to:
  /// **'Email già in uso. Prova ad accedere.'**
  String get authErrEmailInUse;

  /// No description provided for @authErrInvalidEmail.
  ///
  /// In it, this message translates to:
  /// **'Formato email non valido.'**
  String get authErrInvalidEmail;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In it, this message translates to:
  /// **'Password troppo debole. Usa almeno 6 caratteri.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrUserDisabled.
  ///
  /// In it, this message translates to:
  /// **'Account disabilitato. Contatta il supporto.'**
  String get authErrUserDisabled;

  /// No description provided for @authErrOperationNotAllowed.
  ///
  /// In it, this message translates to:
  /// **'Accesso non consentito. Verifica la configurazione Firebase Auth.'**
  String get authErrOperationNotAllowed;

  /// No description provided for @authErrNetwork.
  ///
  /// In it, this message translates to:
  /// **'Problema di rete. Controlla la connessione e riprova.'**
  String get authErrNetwork;

  /// No description provided for @authErrTooManyRequests.
  ///
  /// In it, this message translates to:
  /// **'Troppi tentativi. Attendi qualche minuto e riprova.'**
  String get authErrTooManyRequests;

  /// No description provided for @authErrAuthGeneric.
  ///
  /// In it, this message translates to:
  /// **'Errore di autenticazione. Riprova.'**
  String get authErrAuthGeneric;

  /// No description provided for @authErrStorageNotFound.
  ///
  /// In it, this message translates to:
  /// **'Upload foto non riuscito: Firebase Storage non trova la destinazione. Verifica che il bucket esista e sia attivo nel progetto Firebase.'**
  String get authErrStorageNotFound;

  /// No description provided for @authErrStorageUnauthenticated.
  ///
  /// In it, this message translates to:
  /// **'Upload foto non autorizzato: App Check o autenticazione Firebase non sono configurati correttamente.'**
  String get authErrStorageUnauthenticated;

  /// No description provided for @authErrStoragePermission.
  ///
  /// In it, this message translates to:
  /// **'Permessi insufficienti per caricare la foto. Controlla le regole di Firebase Storage.'**
  String get authErrStoragePermission;

  /// No description provided for @authErrStorageRetry.
  ///
  /// In it, this message translates to:
  /// **'Upload foto interrotto dalla rete o dal server. Riprova.'**
  String get authErrStorageRetry;

  /// No description provided for @authErrStorageGeneric.
  ///
  /// In it, this message translates to:
  /// **'Errore Firebase Storage. Riprova.'**
  String get authErrStorageGeneric;

  /// No description provided for @authErrPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Permessi insufficienti per completare l operazione.'**
  String get authErrPermissionDenied;

  /// No description provided for @authErrUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Servizio temporaneamente non disponibile. Riprova tra poco.'**
  String get authErrUnavailable;

  /// No description provided for @authErrFailedPrecondition.
  ///
  /// In it, this message translates to:
  /// **'Configurazione incompleta del backend. Controlla indici e regole.'**
  String get authErrFailedPrecondition;

  /// No description provided for @authErrFirebaseGeneric.
  ///
  /// In it, this message translates to:
  /// **'Errore Firebase. Riprova.'**
  String get authErrFirebaseGeneric;

  /// No description provided for @authErrTimeout.
  ///
  /// In it, this message translates to:
  /// **'{message} L\'operazione ha impiegato troppo tempo: controlla connessione e GPS e riprova.'**
  String authErrTimeout(String message);

  /// No description provided for @authErrOperationFailed.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita.'**
  String get authErrOperationFailed;

  /// No description provided for @authBlockedBadge.
  ///
  /// In it, this message translates to:
  /// **'Account sospeso'**
  String get authBlockedBadge;

  /// No description provided for @authBlockedTitle.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account è sospeso'**
  String get authBlockedTitle;

  /// No description provided for @authBlockedBody.
  ///
  /// In it, this message translates to:
  /// **'Un moderatore ha sospeso il tuo account per violazione delle regole della community. Non puoi pubblicare segnalazioni né partecipare alle pulizie.'**
  String get authBlockedBody;

  /// No description provided for @authBlockedMistake.
  ///
  /// In it, this message translates to:
  /// **'Pensi che sia un errore?'**
  String get authBlockedMistake;

  /// No description provided for @authBlockedContact.
  ///
  /// In it, this message translates to:
  /// **'Scrivici a {email}'**
  String authBlockedContact(String email);

  /// No description provided for @authSignOut.
  ///
  /// In it, this message translates to:
  /// **'Esci dall\'account'**
  String get authSignOut;

  /// No description provided for @authInstallTitle.
  ///
  /// In it, this message translates to:
  /// **'Installa Trashpotting'**
  String get authInstallTitle;

  /// No description provided for @authInstallBannerBody.
  ///
  /// In it, this message translates to:
  /// **'Aprila dalla schermata Home, come un\'app.'**
  String get authInstallBannerBody;

  /// No description provided for @authInstall.
  ///
  /// In it, this message translates to:
  /// **'Installa'**
  String get authInstall;

  /// No description provided for @authNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get authNotNow;

  /// No description provided for @authInstallIos1.
  ///
  /// In it, this message translates to:
  /// **'Tocca Condividi nella barra del browser.'**
  String get authInstallIos1;

  /// No description provided for @authInstallIos2.
  ///
  /// In it, this message translates to:
  /// **'Scegli \"Aggiungi alla schermata Home\".'**
  String get authInstallIos2;

  /// No description provided for @authInstallIos3.
  ///
  /// In it, this message translates to:
  /// **'Tocca \"Aggiungi\": l\'icona compare tra le app.'**
  String get authInstallIos3;

  /// No description provided for @authInstallAndroid1.
  ///
  /// In it, this message translates to:
  /// **'Apri il menu del browser (in alto a destra).'**
  String get authInstallAndroid1;

  /// No description provided for @authInstallAndroid2.
  ///
  /// In it, this message translates to:
  /// **'Scegli \"Installa app\" o \"Aggiungi a schermata Home\".'**
  String get authInstallAndroid2;

  /// No description provided for @authInstallAndroid3.
  ///
  /// In it, this message translates to:
  /// **'Conferma: l\'icona compare tra le app.'**
  String get authInstallAndroid3;

  /// No description provided for @authInstallSheetBody.
  ///
  /// In it, this message translates to:
  /// **'Tre passi e la trovi sulla schermata Home, come le altre app.'**
  String get authInstallSheetBody;

  /// No description provided for @authGotIt.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get authGotIt;

  /// No description provided for @authPageNotFound.
  ///
  /// In it, this message translates to:
  /// **'Pagina non trovata'**
  String get authPageNotFound;

  /// No description provided for @authGoToMap.
  ///
  /// In it, this message translates to:
  /// **'Vai alla mappa'**
  String get authGoToMap;

  /// No description provided for @authErrTooManyEmails.
  ///
  /// In it, this message translates to:
  /// **'Ti abbiamo appena mandato una mail: aspetta un minuto e controlla anche nello spam.'**
  String get authErrTooManyEmails;

  /// No description provided for @langAuto.
  ///
  /// In it, this message translates to:
  /// **'Automatica (lingua del telefono)'**
  String get langAuto;

  /// No description provided for @langItalian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get langItalian;

  /// No description provided for @langEnglish.
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @settingsLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get settingsLanguage;

  /// No description provided for @commonCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get commonConfirm;

  /// No description provided for @commonOk.
  ///
  /// In it, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get commonBack;

  /// No description provided for @commonYes.
  ///
  /// In it, this message translates to:
  /// **'Sì'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento…'**
  String get commonLoading;

  /// No description provided for @commonGenericError.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto. Riprova.'**
  String get commonGenericError;

  /// No description provided for @commonNetworkError.
  ///
  /// In it, this message translates to:
  /// **'Connessione assente. Controlla la rete e riprova.'**
  String get commonNetworkError;

  /// No description provided for @detailVoteFailed.
  ///
  /// In it, this message translates to:
  /// **'Voto non registrato.'**
  String get detailVoteFailed;

  /// No description provided for @detailShareText.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione Trashpotting — {status}\n{title}\n{address}'**
  String detailShareText(String status, String title, String address);

  /// No description provided for @detailShareEvent.
  ///
  /// In it, this message translates to:
  /// **'Vieni a ripulire con me! Pulizia di gruppo {when}\n{address}'**
  String detailShareEvent(String when, String address);

  /// No description provided for @detailLoginRequired.
  ///
  /// In it, this message translates to:
  /// **'Devi effettuare il login per modificare il report.'**
  String get detailLoginRequired;

  /// No description provided for @detailActionFailed.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita.'**
  String get detailActionFailed;

  /// No description provided for @detailPickFutureTime.
  ///
  /// In it, this message translates to:
  /// **'Scegli un orario futuro per l\'evento.'**
  String get detailPickFutureTime;

  /// No description provided for @detailTakeFinalPhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta foto finale'**
  String get detailTakeFinalPhoto;

  /// No description provided for @detailNetworkError.
  ///
  /// In it, this message translates to:
  /// **'Errore di rete. Controlla la connessione.'**
  String get detailNetworkError;

  /// No description provided for @detailUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione non disponibile o eliminata.'**
  String get detailUnavailable;

  /// No description provided for @detailPendingHidden.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione in fase di approvazione.\nSarà visibile a tutti appena verrà controllata.'**
  String get detailPendingHidden;

  /// No description provided for @detailPendingAdminNote.
  ///
  /// In it, this message translates to:
  /// **'In attesa di approvazione. Controlla la foto: se è adatta approvala, altrimenti rifiutala.'**
  String get detailPendingAdminNote;

  /// No description provided for @detailPendingOwnerNote.
  ///
  /// In it, this message translates to:
  /// **'In attesa di approvazione: la vedranno tutti appena un admin l\'avrà controllata. Il punto arriva allora.'**
  String get detailPendingOwnerNote;

  /// No description provided for @detailGoneNote.
  ///
  /// In it, this message translates to:
  /// **'Più persone sul posto hanno indicato che questo rifiuto non c\'è più.'**
  String get detailGoneNote;

  /// No description provided for @detailCleaningOwnNote.
  ///
  /// In it, this message translates to:
  /// **'Stai pulendo questa zona. Quando hai finito, scatta la foto finale.'**
  String get detailCleaningOwnNote;

  /// No description provided for @detailCleaningByNote.
  ///
  /// In it, this message translates to:
  /// **'Pulizia in corso da parte di {name}.'**
  String detailCleaningByNote(String name);

  /// No description provided for @detailShare.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get detailShare;

  /// No description provided for @detailGoBack.
  ///
  /// In it, this message translates to:
  /// **'Torna indietro'**
  String get detailGoBack;

  /// No description provided for @detailCleanedBy.
  ///
  /// In it, this message translates to:
  /// **'Pulita da {name}'**
  String detailCleanedBy(String name);

  /// No description provided for @detailThanksArea.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Questa zona è di nuovo pulita.'**
  String get detailThanksArea;

  /// No description provided for @detailThanksPlace.
  ///
  /// In it, this message translates to:
  /// **'Grazie! {place} è di nuovo pulita.'**
  String detailThanksPlace(String place);

  /// No description provided for @detailPointsBadge.
  ///
  /// In it, this message translates to:
  /// **'+{points} pt'**
  String detailPointsBadge(int points);

  /// No description provided for @detailUnitMinutes.
  ///
  /// In it, this message translates to:
  /// **'min'**
  String get detailUnitMinutes;

  /// No description provided for @detailUnitHours.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{ora} other{ore}}'**
  String detailUnitHours(int count);

  /// No description provided for @detailUnitDays.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{giorno} other{giorni}}'**
  String detailUnitDays(int count);

  /// No description provided for @detailFromYou.
  ///
  /// In it, this message translates to:
  /// **'da te'**
  String get detailFromYou;

  /// No description provided for @detailToCleanIt.
  ///
  /// In it, this message translates to:
  /// **'per pulirla'**
  String get detailToCleanIt;

  /// No description provided for @detailAgo.
  ///
  /// In it, this message translates to:
  /// **'fa'**
  String get detailAgo;

  /// No description provided for @detailAgoBy.
  ///
  /// In it, this message translates to:
  /// **'fa, da {name}'**
  String detailAgoBy(String name);

  /// No description provided for @detailConfirmations.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{conferma} other{conferme}}'**
  String detailConfirmations(int count);

  /// No description provided for @detailParkingNearby.
  ///
  /// In it, this message translates to:
  /// **'Parcheggio vicino'**
  String get detailParkingNearby;

  /// No description provided for @detailNoParkingNearby.
  ///
  /// In it, this message translates to:
  /// **'Niente parcheggio vicino'**
  String get detailNoParkingNearby;

  /// No description provided for @detailCleanupInfoTitle.
  ///
  /// In it, this message translates to:
  /// **'Per pulirla'**
  String get detailCleanupInfoTitle;

  /// No description provided for @detailOpenOnMap.
  ///
  /// In it, this message translates to:
  /// **'Apri su mappa'**
  String get detailOpenOnMap;

  /// No description provided for @detailCreateEvent.
  ///
  /// In it, this message translates to:
  /// **'Crea evento'**
  String get detailCreateEvent;

  /// No description provided for @detailWantToClean.
  ///
  /// In it, this message translates to:
  /// **'Voglio pulire'**
  String get detailWantToClean;

  /// No description provided for @detailStartCleanup.
  ///
  /// In it, this message translates to:
  /// **'Inizia la pulizia'**
  String get detailStartCleanup;

  /// No description provided for @detailJoinEvent.
  ///
  /// In it, this message translates to:
  /// **'Partecipa all\'evento'**
  String get detailJoinEvent;

  /// No description provided for @detailMarkCleaned.
  ///
  /// In it, this message translates to:
  /// **'Segna come pulita'**
  String get detailMarkCleaned;

  /// No description provided for @detailReject.
  ///
  /// In it, this message translates to:
  /// **'Rifiuta'**
  String get detailReject;

  /// No description provided for @detailApprove.
  ///
  /// In it, this message translates to:
  /// **'Approva'**
  String get detailApprove;

  /// No description provided for @detailFlagContent.
  ///
  /// In it, this message translates to:
  /// **'Segnala contenuto'**
  String get detailFlagContent;

  /// No description provided for @detailRemoveReport.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi segnalazione'**
  String get detailRemoveReport;

  /// No description provided for @detailBlockAuthor.
  ///
  /// In it, this message translates to:
  /// **'Blocca autore'**
  String get detailBlockAuthor;

  /// No description provided for @detailMoreOptions.
  ///
  /// In it, this message translates to:
  /// **'Altre opzioni'**
  String get detailMoreOptions;

  /// No description provided for @detailPhotoBefore.
  ///
  /// In it, this message translates to:
  /// **'Prima'**
  String get detailPhotoBefore;

  /// No description provided for @detailPhotoAfter.
  ///
  /// In it, this message translates to:
  /// **'Dopo'**
  String get detailPhotoAfter;

  /// No description provided for @detailPhotoSemantics.
  ///
  /// In it, this message translates to:
  /// **'Foto {label}'**
  String detailPhotoSemantics(String label);

  /// No description provided for @detailImageUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Immagine non disponibile'**
  String get detailImageUnavailable;

  /// No description provided for @detailTodayAt.
  ///
  /// In it, this message translates to:
  /// **'oggi, {time}'**
  String detailTodayAt(String time);

  /// No description provided for @detailYesterdayAt.
  ///
  /// In it, this message translates to:
  /// **'ieri, {time}'**
  String detailYesterdayAt(String time);

  /// No description provided for @detailStepToClean.
  ///
  /// In it, this message translates to:
  /// **'Da pulire'**
  String get detailStepToClean;

  /// No description provided for @detailStepReported.
  ///
  /// In it, this message translates to:
  /// **'Segnalata'**
  String get detailStepReported;

  /// No description provided for @detailStepEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get detailStepEvent;

  /// No description provided for @detailStepInProgress.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get detailStepInProgress;

  /// No description provided for @detailStepCleaned.
  ///
  /// In it, this message translates to:
  /// **'Pulita'**
  String get detailStepCleaned;

  /// No description provided for @detailStatusSemantics.
  ///
  /// In it, this message translates to:
  /// **'Stato: {status}'**
  String detailStatusSemantics(String status);

  /// No description provided for @detailVoteWaitGps.
  ///
  /// In it, this message translates to:
  /// **'Attendi la posizione GPS per poter rispondere.'**
  String get detailVoteWaitGps;

  /// No description provided for @detailVoteTooFar.
  ///
  /// In it, this message translates to:
  /// **'Avvicinati per rispondere: devi essere entro {radius} m (ora sei a {distance}).'**
  String detailVoteTooFar(int radius, String distance);

  /// No description provided for @detailVoteTitle.
  ///
  /// In it, this message translates to:
  /// **'È ancora lì?'**
  String get detailVoteTitle;

  /// No description provided for @detailVoteSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Se passi di qui, aiuta la community a tenere la mappa aggiornata.'**
  String get detailVoteSubtitle;

  /// No description provided for @detailVoteThanksPresent.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Hai confermato che è ancora lì.'**
  String get detailVoteThanksPresent;

  /// No description provided for @detailVoteThanksGone.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Se lo confermano altre persone, sparisce dalla mappa.'**
  String get detailVoteThanksGone;

  /// No description provided for @detailVotePresent.
  ///
  /// In it, this message translates to:
  /// **'Sì, è ancora lì'**
  String get detailVotePresent;

  /// No description provided for @detailVoteGone.
  ///
  /// In it, this message translates to:
  /// **'Non c\'è più'**
  String get detailVoteGone;

  /// No description provided for @detailEventTitle.
  ///
  /// In it, this message translates to:
  /// **'Evento di pulizia'**
  String get detailEventTitle;

  /// No description provided for @detailEventWhen.
  ///
  /// In it, this message translates to:
  /// **'{day} alle {time} · organizza {name}'**
  String detailEventWhen(String day, String time, String name);

  /// No description provided for @detailNoParticipants.
  ///
  /// In it, this message translates to:
  /// **'Ancora nessun partecipante: sii il primo!'**
  String get detailNoParticipants;

  /// No description provided for @detailOnlyYou.
  ///
  /// In it, this message translates to:
  /// **'Partecipi solo tu'**
  String get detailOnlyYou;

  /// No description provided for @detailYouAndOthers.
  ///
  /// In it, this message translates to:
  /// **'Tu e altri {count}'**
  String detailYouAndOthers(int count);

  /// No description provided for @detailParticipants.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 partecipante} other{{count} partecipanti}}'**
  String detailParticipants(int count);

  /// No description provided for @detailSeeAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutti'**
  String get detailSeeAll;

  /// No description provided for @detailParticipantsTitle.
  ///
  /// In it, this message translates to:
  /// **'Partecipanti ({count})'**
  String detailParticipantsTitle(int count);

  /// No description provided for @detailYouName.
  ///
  /// In it, this message translates to:
  /// **'Tu, {name}'**
  String detailYouName(String name);

  /// No description provided for @detailOrganizerSemantics.
  ///
  /// In it, this message translates to:
  /// **'organizza'**
  String get detailOrganizerSemantics;

  /// No description provided for @detailOrganizer.
  ///
  /// In it, this message translates to:
  /// **'Organizza'**
  String get detailOrganizer;

  /// No description provided for @detailVoteConfirmedMsg.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Hai confermato la segnalazione (+{points} punto).'**
  String detailVoteConfirmedMsg(int points);

  /// No description provided for @detailVoteUpdatedMsg.
  ///
  /// In it, this message translates to:
  /// **'Grazie per l\'aggiornamento (+{points} punto).'**
  String detailVoteUpdatedMsg(int points);

  /// No description provided for @detailCleanupTakenMsg.
  ///
  /// In it, this message translates to:
  /// **'Pulizia presa in carico.'**
  String get detailCleanupTakenMsg;

  /// No description provided for @detailJoinedMsg.
  ///
  /// In it, this message translates to:
  /// **'Partecipazione confermata.'**
  String get detailJoinedMsg;

  /// No description provided for @detailEventCreatedMsg.
  ///
  /// In it, this message translates to:
  /// **'Evento creato.'**
  String get detailEventCreatedMsg;

  /// No description provided for @detailMarkedCleanedMsg.
  ///
  /// In it, this message translates to:
  /// **'Report segnato come ripulito.'**
  String get detailMarkedCleanedMsg;

  /// No description provided for @detailQuotaExceeded.
  ///
  /// In it, this message translates to:
  /// **'Hai raggiunto il limite di {max} segnalazioni per oggi. Grazie per l\'impegno: riprova domani!'**
  String detailQuotaExceeded(int max);

  /// No description provided for @detailMyReportsTitle.
  ///
  /// In it, this message translates to:
  /// **'Le mie segnalazioni'**
  String get detailMyReportsTitle;

  /// No description provided for @detailMyReportsSignIn.
  ///
  /// In it, this message translates to:
  /// **'Accedi per vedere le tue segnalazioni.'**
  String get detailMyReportsSignIn;

  /// No description provided for @detailMyReportsErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni non disponibili'**
  String get detailMyReportsErrorTitle;

  /// No description provided for @detailMyReportsErrorMessage.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione e riprova.'**
  String get detailMyReportsErrorMessage;

  /// No description provided for @detailMyReportsEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora inviato segnalazioni.'**
  String get detailMyReportsEmptyTitle;

  /// No description provided for @detailMyReportsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Hai visto dei rifiuti in giro? Una foto e la posizione: bastano 10 secondi.'**
  String get detailMyReportsEmptyMessage;

  /// No description provided for @detailMyReportsEmptyNoteLead.
  ///
  /// In it, this message translates to:
  /// **'La prima vale 1 punto'**
  String get detailMyReportsEmptyNoteLead;

  /// No description provided for @detailMyReportsEmptyNoteText.
  ///
  /// In it, this message translates to:
  /// **'e ti fa entrare in classifica'**
  String get detailMyReportsEmptyNoteText;

  /// No description provided for @detailMyReportsEmptyAction.
  ///
  /// In it, this message translates to:
  /// **'Fai la prima segnalazione'**
  String get detailMyReportsEmptyAction;

  /// No description provided for @detailNotifUpdateFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aggiornare la notifica.'**
  String get detailNotifUpdateFailed;

  /// No description provided for @detailNotifTitle.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get detailNotifTitle;

  /// No description provided for @detailNotifSignInTitle.
  ///
  /// In it, this message translates to:
  /// **'Accedi per vedere le notifiche'**
  String get detailNotifSignInTitle;

  /// No description provided for @detailNotifSignInMessage.
  ///
  /// In it, this message translates to:
  /// **'Qui trovi gli aggiornamenti sulle tue segnalazioni e sugli eventi a cui partecipi.'**
  String get detailNotifSignInMessage;

  /// No description provided for @detailNotifErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le notifiche'**
  String get detailNotifErrorTitle;

  /// No description provided for @detailNotifErrorMessage.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione e riapri la pagina.'**
  String get detailNotifErrorMessage;

  /// No description provided for @detailNotifUnread.
  ///
  /// In it, this message translates to:
  /// **'Non letta'**
  String get detailNotifUnread;

  /// No description provided for @detailNotifEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna notifica'**
  String get detailNotifEmptyTitle;

  /// No description provided for @detailNotifEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Qui arrivano gli aggiornamenti: quando una tua segnalazione viene ripulita, il promemoria degli eventi e i nuovi rifiuti vicino a te.'**
  String get detailNotifEmptyMessage;

  /// No description provided for @detailNotifUntitled.
  ///
  /// In it, this message translates to:
  /// **'Senza titolo'**
  String get detailNotifUntitled;

  /// No description provided for @detailTimeNow.
  ///
  /// In it, this message translates to:
  /// **'ora'**
  String get detailTimeNow;

  /// No description provided for @detailTimeMinutesAgo.
  ///
  /// In it, this message translates to:
  /// **'{minutes} min fa'**
  String detailTimeMinutesAgo(int minutes);

  /// No description provided for @detailTimeHoursAgo.
  ///
  /// In it, this message translates to:
  /// **'{hours, plural, =1{1 ora fa} other{{hours} ore fa}}'**
  String detailTimeHoursAgo(int hours);

  /// No description provided for @detailTimeYesterday.
  ///
  /// In it, this message translates to:
  /// **'ieri'**
  String get detailTimeYesterday;

  /// No description provided for @detailTimeDaysAgo.
  ///
  /// In it, this message translates to:
  /// **'{days} giorni fa'**
  String detailTimeDaysAgo(int days);

  /// No description provided for @detailTimeDate.
  ///
  /// In it, this message translates to:
  /// **'{day}/{month}/{year}'**
  String detailTimeDate(String day, String month, String year);

  /// No description provided for @detailWeekdaysShort.
  ///
  /// In it, this message translates to:
  /// **'lun,mar,mer,gio,ven,sab,dom'**
  String get detailWeekdaysShort;

  /// No description provided for @detailMonthsShort.
  ///
  /// In it, this message translates to:
  /// **'gen,feb,mar,apr,mag,giu,lug,ago,set,ott,nov,dic'**
  String get detailMonthsShort;

  /// No description provided for @mapNavMap.
  ///
  /// In it, this message translates to:
  /// **'Mappa'**
  String get mapNavMap;

  /// No description provided for @mapNavLeaderboard.
  ///
  /// In it, this message translates to:
  /// **'Classifica'**
  String get mapNavLeaderboard;

  /// No description provided for @mapNavProfile.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get mapNavProfile;

  /// No description provided for @mapNavReport.
  ///
  /// In it, this message translates to:
  /// **'Segnala'**
  String get mapNavReport;

  /// No description provided for @mapNavReportSemantics.
  ///
  /// In it, this message translates to:
  /// **'Segnala un trashpot, più 1 punto'**
  String get mapNavReportSemantics;

  /// No description provided for @mapHeaderBadge.
  ///
  /// In it, this message translates to:
  /// **'{label}, ci sono novità'**
  String mapHeaderBadge(String label);

  /// No description provided for @mapHeaderNotifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get mapHeaderNotifications;

  /// No description provided for @mapHeaderPoints.
  ///
  /// In it, this message translates to:
  /// **'I tuoi punti: {points}'**
  String mapHeaderPoints(int points);

  /// No description provided for @mapGroupToClean.
  ///
  /// In it, this message translates to:
  /// **'Da pulire'**
  String get mapGroupToClean;

  /// No description provided for @mapGroupInProgress.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get mapGroupInProgress;

  /// No description provided for @mapGroupEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get mapGroupEvent;

  /// No description provided for @mapGroupCleaned.
  ///
  /// In it, this message translates to:
  /// **'Pulite'**
  String get mapGroupCleaned;

  /// No description provided for @mapStatusOpen.
  ///
  /// In it, this message translates to:
  /// **'Aperta'**
  String get mapStatusOpen;

  /// No description provided for @mapStatusWorking.
  ///
  /// In it, this message translates to:
  /// **'In lavorazione'**
  String get mapStatusWorking;

  /// No description provided for @mapStatusClean.
  ///
  /// In it, this message translates to:
  /// **'Pulita'**
  String get mapStatusClean;

  /// No description provided for @mapStatusReported.
  ///
  /// In it, this message translates to:
  /// **'Segnalata'**
  String get mapStatusReported;

  /// No description provided for @mapStatusEventCreated.
  ///
  /// In it, this message translates to:
  /// **'Evento creato'**
  String get mapStatusEventCreated;

  /// No description provided for @mapStatusCleaning.
  ///
  /// In it, this message translates to:
  /// **'Pulizia in corso'**
  String get mapStatusCleaning;

  /// No description provided for @mapStatusCleanedUp.
  ///
  /// In it, this message translates to:
  /// **'Ripulita'**
  String get mapStatusCleanedUp;

  /// No description provided for @mapStatusGone.
  ///
  /// In it, this message translates to:
  /// **'Sparita'**
  String get mapStatusGone;

  /// No description provided for @mapSizeSmall.
  ///
  /// In it, this message translates to:
  /// **'Un sacchetto'**
  String get mapSizeSmall;

  /// No description provided for @mapSizeSmallPeople.
  ///
  /// In it, this message translates to:
  /// **'1 persona'**
  String get mapSizeSmallPeople;

  /// No description provided for @mapSizeMedium.
  ///
  /// In it, this message translates to:
  /// **'Qualche sacco'**
  String get mapSizeMedium;

  /// No description provided for @mapSizeMediumPeople.
  ///
  /// In it, this message translates to:
  /// **'2–3 persone'**
  String get mapSizeMediumPeople;

  /// No description provided for @mapSizeLarge.
  ///
  /// In it, this message translates to:
  /// **'Molti sacchi'**
  String get mapSizeLarge;

  /// No description provided for @mapSizeLargePeople.
  ///
  /// In it, this message translates to:
  /// **'+3 persone'**
  String get mapSizeLargePeople;

  /// No description provided for @mapPlaceBeach.
  ///
  /// In it, this message translates to:
  /// **'Spiaggia'**
  String get mapPlaceBeach;

  /// No description provided for @mapPlacePark.
  ///
  /// In it, this message translates to:
  /// **'Parco'**
  String get mapPlacePark;

  /// No description provided for @mapPlaceRoadside.
  ///
  /// In it, this message translates to:
  /// **'Bordo strada'**
  String get mapPlaceRoadside;

  /// No description provided for @mapPlaceParking.
  ///
  /// In it, this message translates to:
  /// **'Parcheggio'**
  String get mapPlaceParking;

  /// No description provided for @mapPlaceRiver.
  ///
  /// In it, this message translates to:
  /// **'Lungo fiume'**
  String get mapPlaceRiver;

  /// No description provided for @mapWasteAbandoned.
  ///
  /// In it, this message translates to:
  /// **'Rifiuti abbandonati'**
  String get mapWasteAbandoned;

  /// No description provided for @mapWasteDump.
  ///
  /// In it, this message translates to:
  /// **'Discarica abusiva'**
  String get mapWasteDump;

  /// No description provided for @mapWasteHazardous.
  ///
  /// In it, this message translates to:
  /// **'Rifiuti pericolosi'**
  String get mapWasteHazardous;

  /// No description provided for @mapWasteGeneric.
  ///
  /// In it, this message translates to:
  /// **'Rifiuti'**
  String get mapWasteGeneric;

  /// No description provided for @mapAddressFallback.
  ///
  /// In it, this message translates to:
  /// **'Posizione rilevata dal dispositivo'**
  String get mapAddressFallback;

  /// No description provided for @mapCardPending.
  ///
  /// In it, this message translates to:
  /// **'In approvazione'**
  String get mapCardPending;

  /// No description provided for @mapCardToClean.
  ///
  /// In it, this message translates to:
  /// **'Da pulire'**
  String get mapCardToClean;

  /// No description provided for @mapCardTaken.
  ///
  /// In it, this message translates to:
  /// **'Presa in carico'**
  String get mapCardTaken;

  /// No description provided for @mapCardCleaning.
  ///
  /// In it, this message translates to:
  /// **'Pulizia in corso'**
  String get mapCardCleaning;

  /// No description provided for @mapCardEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get mapCardEvent;

  /// No description provided for @mapCardEventOn.
  ///
  /// In it, this message translates to:
  /// **'Evento {day}'**
  String mapCardEventOn(String day);

  /// No description provided for @mapCardCleaned.
  ///
  /// In it, this message translates to:
  /// **'Pulita'**
  String get mapCardCleaned;

  /// No description provided for @mapCardGone.
  ///
  /// In it, this message translates to:
  /// **'Sparita'**
  String get mapCardGone;

  /// No description provided for @mapCardDistance.
  ///
  /// In it, this message translates to:
  /// **'a {distance}'**
  String mapCardDistance(String distance);

  /// No description provided for @mapGpsUnavailableError.
  ///
  /// In it, this message translates to:
  /// **'GPS non disponibile: {error}'**
  String mapGpsUnavailableError(String error);

  /// No description provided for @mapNoMapsTitle.
  ///
  /// In it, this message translates to:
  /// **'Google Maps è disponibile su Android, iOS e web.'**
  String get mapNoMapsTitle;

  /// No description provided for @mapNoMapsMessage.
  ///
  /// In it, this message translates to:
  /// **'Esegui l\'app su emulatore/dispositivo o Chrome per vedere la mappa.'**
  String get mapNoMapsMessage;

  /// No description provided for @mapReportsUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni non disponibili'**
  String get mapReportsUnavailable;

  /// No description provided for @mapCheckConnection.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione e riprova.'**
  String get mapCheckConnection;

  /// No description provided for @mapReportCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 segnalazione} other{{count} segnalazioni}}'**
  String mapReportCount(int count);

  /// No description provided for @mapSubtitleRecent.
  ///
  /// In it, this message translates to:
  /// **'{countLabel} recenti · posizione non disponibile'**
  String mapSubtitleRecent(String countLabel);

  /// No description provided for @mapSubtitleWithin.
  ///
  /// In it, this message translates to:
  /// **'{countLabel} entro {km} km'**
  String mapSubtitleWithin(String countLabel, int km);

  /// No description provided for @mapEmptyFiltered.
  ///
  /// In it, this message translates to:
  /// **'Nessuna segnalazione con questi filtri.'**
  String get mapEmptyFiltered;

  /// No description provided for @mapEmptyRadius.
  ///
  /// In it, this message translates to:
  /// **'Nessuna segnalazione entro {km} km.\nProva ad allargare il raggio.'**
  String mapEmptyRadius(int km);

  /// No description provided for @mapEmptyRadiusFiltered.
  ///
  /// In it, this message translates to:
  /// **'Nessuna segnalazione entro {km} km con questi filtri.\nProva ad allargare il raggio o a scegliere altri stati.'**
  String mapEmptyRadiusFiltered(int km);

  /// No description provided for @mapSatelliteView.
  ///
  /// In it, this message translates to:
  /// **'Vista satellite'**
  String get mapSatelliteView;

  /// No description provided for @mapMapView.
  ///
  /// In it, this message translates to:
  /// **'Vista mappa'**
  String get mapMapView;

  /// No description provided for @mapCenterOnMe.
  ///
  /// In it, this message translates to:
  /// **'Centra sulla mia posizione'**
  String get mapCenterOnMe;

  /// No description provided for @mapRecentReports.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni recenti'**
  String get mapRecentReports;

  /// No description provided for @mapNearYou.
  ///
  /// In it, this message translates to:
  /// **'Vicino a te'**
  String get mapNearYou;

  /// No description provided for @mapAllReports.
  ///
  /// In it, this message translates to:
  /// **'Tutte le segnalazioni'**
  String get mapAllReports;

  /// No description provided for @mapSeeAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutte'**
  String get mapSeeAll;

  /// No description provided for @mapEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Niente da queste parti'**
  String get mapEmptyTitle;

  /// No description provided for @mapNudgeTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 punto da pulire qui vicino.} other{{count} punti da pulire qui vicino.}}'**
  String mapNudgeTitle(int count);

  /// No description provided for @mapNudgeSemantics.
  ///
  /// In it, this message translates to:
  /// **'Ogni pulizia vale {points} punti, in tutto {total}.'**
  String mapNudgeSemantics(int points, int total);

  /// No description provided for @mapNudgeWorth.
  ///
  /// In it, this message translates to:
  /// **'Ogni pulizia vale {points} punti.'**
  String mapNudgeWorth(int points);

  /// No description provided for @mapFilterAllStatuses.
  ///
  /// In it, this message translates to:
  /// **'Tutti gli stati'**
  String get mapFilterAllStatuses;

  /// No description provided for @mapFilterStatusCount.
  ///
  /// In it, this message translates to:
  /// **'{count} stati'**
  String mapFilterStatusCount(int count);

  /// No description provided for @mapRadiusTooltip.
  ///
  /// In it, this message translates to:
  /// **'Raggio di ricerca'**
  String get mapRadiusTooltip;

  /// No description provided for @mapRadiusWithin.
  ///
  /// In it, this message translates to:
  /// **'Entro {km} km'**
  String mapRadiusWithin(int km);

  /// No description provided for @mapRadiusKm.
  ///
  /// In it, this message translates to:
  /// **'{km} km'**
  String mapRadiusKm(int km);

  /// No description provided for @mapRadius.
  ///
  /// In it, this message translates to:
  /// **'Raggio'**
  String get mapRadius;

  /// No description provided for @mapFilterShowAll.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutti'**
  String get mapFilterShowAll;

  /// No description provided for @mapFilterSemantics.
  ///
  /// In it, this message translates to:
  /// **'Filtra per stato: {label}'**
  String mapFilterSemantics(String label);

  /// No description provided for @mapReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnala'**
  String get mapReportTitle;

  /// No description provided for @mapReadyCount.
  ///
  /// In it, this message translates to:
  /// **'{ready} di 3 pronti'**
  String mapReadyCount(int ready);

  /// No description provided for @mapStepPhoto.
  ///
  /// In it, this message translates to:
  /// **'Foto'**
  String get mapStepPhoto;

  /// No description provided for @mapStepPosition.
  ///
  /// In it, this message translates to:
  /// **'Posizione'**
  String get mapStepPosition;

  /// No description provided for @mapStepSize.
  ///
  /// In it, this message translates to:
  /// **'Quantità'**
  String get mapStepSize;

  /// No description provided for @mapStepDone.
  ///
  /// In it, this message translates to:
  /// **'fatto'**
  String get mapStepDone;

  /// No description provided for @mapStepTodo.
  ///
  /// In it, this message translates to:
  /// **'da fare'**
  String get mapStepTodo;

  /// No description provided for @mapHowMuch.
  ///
  /// In it, this message translates to:
  /// **'Quanto ce n\'è?'**
  String get mapHowMuch;

  /// No description provided for @mapWhatTrash.
  ///
  /// In it, this message translates to:
  /// **'Che rifiuti hai trovato?'**
  String get mapWhatTrash;

  /// No description provided for @mapWhereIsIt.
  ///
  /// In it, this message translates to:
  /// **'Dove si trova?'**
  String get mapWhereIsIt;

  /// No description provided for @mapParkingNearby.
  ///
  /// In it, this message translates to:
  /// **'Parcheggio vicino?'**
  String get mapParkingNearby;

  /// No description provided for @mapDescription.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get mapDescription;

  /// No description provided for @mapDescriptionHint.
  ///
  /// In it, this message translates to:
  /// **'Es. sacchi neri a bordo strada, vicino al parcheggio'**
  String get mapDescriptionHint;

  /// No description provided for @mapExtrasTitle.
  ///
  /// In it, this message translates to:
  /// **'Info aggiuntive'**
  String get mapExtrasTitle;

  /// No description provided for @mapExtrasEmpty.
  ///
  /// In it, this message translates to:
  /// **'Tipo, luogo, parcheggio, descrizione'**
  String get mapExtrasEmpty;

  /// No description provided for @mapExtrasFilled.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 compilata su 4} other{{count} compilate su 4}}'**
  String mapExtrasFilled(int count);

  /// No description provided for @mapDuplicateTitle.
  ///
  /// In it, this message translates to:
  /// **'Forse è già stato segnalato'**
  String get mapDuplicateTitle;

  /// No description provided for @mapDuplicateBody.
  ///
  /// In it, this message translates to:
  /// **'A {meters} m da qui c\'è già una segnalazione ancora da pulire:'**
  String mapDuplicateBody(int meters);

  /// No description provided for @mapDuplicateOthers.
  ///
  /// In it, this message translates to:
  /// **'(e altre {count} vicine)'**
  String mapDuplicateOthers(int count);

  /// No description provided for @mapDuplicateHint.
  ///
  /// In it, this message translates to:
  /// **'Se è lo stesso rifiuto, aprila invece di crearne una nuova.'**
  String get mapDuplicateHint;

  /// No description provided for @mapDuplicateSendAnyway.
  ///
  /// In it, this message translates to:
  /// **'È un altro, invia'**
  String get mapDuplicateSendAnyway;

  /// No description provided for @mapDuplicateOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri quella'**
  String get mapDuplicateOpen;

  /// No description provided for @mapPhotoAttached.
  ///
  /// In it, this message translates to:
  /// **'Foto allegata alla segnalazione.'**
  String get mapPhotoAttached;

  /// No description provided for @mapPhotoPickError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile selezionare la foto.'**
  String get mapPhotoPickError;

  /// No description provided for @mapGpsAcquired.
  ///
  /// In it, this message translates to:
  /// **'Posizione GPS acquisita.'**
  String get mapGpsAcquired;

  /// No description provided for @mapLocationError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile ottenere la posizione attuale del dispositivo.'**
  String get mapLocationError;

  /// No description provided for @mapPhotoAttachedLabel.
  ///
  /// In it, this message translates to:
  /// **'Foto allegata'**
  String get mapPhotoAttachedLabel;

  /// No description provided for @mapChangePhoto.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto'**
  String get mapChangePhoto;

  /// No description provided for @mapAddPhotoLabel.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una foto dei rifiuti'**
  String get mapAddPhotoLabel;

  /// No description provided for @mapTakeOrChoosePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta o scegli una foto'**
  String get mapTakeOrChoosePhoto;

  /// No description provided for @mapPhotoPrivacyHint.
  ///
  /// In it, this message translates to:
  /// **'Inquadra solo i rifiuti: niente volti né targhe.'**
  String get mapPhotoPrivacyHint;

  /// No description provided for @mapGpsResolving.
  ///
  /// In it, this message translates to:
  /// **'Recupero posizione…'**
  String get mapGpsResolving;

  /// No description provided for @mapGpsUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Posizione non disponibile'**
  String get mapGpsUnavailable;

  /// No description provided for @mapGpsWait.
  ///
  /// In it, this message translates to:
  /// **'Attendi qualche secondo'**
  String get mapGpsWait;

  /// No description provided for @mapGpsTapToRetry.
  ///
  /// In it, this message translates to:
  /// **'Tocca il mirino per riprovare'**
  String get mapGpsTapToRetry;

  /// No description provided for @mapGpsAccuracy.
  ///
  /// In it, this message translates to:
  /// **'GPS, precisione {meters} m'**
  String mapGpsAccuracy(int meters);

  /// No description provided for @mapGpsRefresh.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna posizione'**
  String get mapGpsRefresh;

  /// No description provided for @mapNearbyAlready.
  ///
  /// In it, this message translates to:
  /// **'C\'è già una segnalazione a {meters} m.'**
  String mapNearbyAlready(int meters);

  /// No description provided for @mapNearbyPending.
  ///
  /// In it, this message translates to:
  /// **'È in attesa di approvazione: se sono gli stessi rifiuti, non serve inviarne un\'altra.'**
  String get mapNearbyPending;

  /// No description provided for @mapNearbyConfirm.
  ///
  /// In it, this message translates to:
  /// **'Se sono gli stessi rifiuti, confermala: vale comunque {points} punto.'**
  String mapNearbyConfirm(int points);

  /// No description provided for @mapViewReport.
  ///
  /// In it, this message translates to:
  /// **'Vedi segnalazione'**
  String get mapViewReport;

  /// No description provided for @mapSending.
  ///
  /// In it, this message translates to:
  /// **'Invio in corso…'**
  String get mapSending;

  /// No description provided for @mapSendReport.
  ///
  /// In it, this message translates to:
  /// **'Invia segnalazione'**
  String get mapSendReport;

  /// No description provided for @mapPointsBadge.
  ///
  /// In it, this message translates to:
  /// **'+{points} pt'**
  String mapPointsBadge(int points);

  /// No description provided for @mapTakePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta foto'**
  String get mapTakePhoto;

  /// No description provided for @mapChooseFromGallery.
  ///
  /// In it, this message translates to:
  /// **'Scegli dalla galleria'**
  String get mapChooseFromGallery;

  /// No description provided for @mapSubmitted.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione inviata! Sarà visibile a tutti dopo un breve controllo.'**
  String get mapSubmitted;

  /// No description provided for @mapSubmitFailed.
  ///
  /// In it, this message translates to:
  /// **'Invio segnalazione non riuscito.'**
  String get mapSubmitFailed;

  /// No description provided for @mapBackendUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Backend non disponibile: verifica Firebase e riprova.'**
  String get mapBackendUnavailable;

  /// No description provided for @mapErrorPhotoMissing.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una foto dei rifiuti.'**
  String get mapErrorPhotoMissing;

  /// No description provided for @mapErrorLocationMissing.
  ///
  /// In it, this message translates to:
  /// **'Posizione non disponibile: attiva il GPS e riprova.'**
  String get mapErrorLocationMissing;

  /// No description provided for @mapErrorSizeMissing.
  ///
  /// In it, this message translates to:
  /// **'Indica quanti rifiuti ci sono.'**
  String get mapErrorSizeMissing;

  /// No description provided for @mapErrorInvalidPhoto.
  ///
  /// In it, this message translates to:
  /// **'Foto non valida o danneggiata. Scegline un\'altra.'**
  String get mapErrorInvalidPhoto;

  /// No description provided for @mapErrorLocationServicesOff.
  ///
  /// In it, this message translates to:
  /// **'Servizi di localizzazione disattivati sul dispositivo.'**
  String get mapErrorLocationServicesOff;

  /// No description provided for @mapErrorLocationDenied.
  ///
  /// In it, this message translates to:
  /// **'Permesso posizione negato.'**
  String get mapErrorLocationDenied;

  /// No description provided for @mapGateOffBadge.
  ///
  /// In it, this message translates to:
  /// **'Posizione disattivata'**
  String get mapGateOffBadge;

  /// No description provided for @mapGateOffTitle.
  ///
  /// In it, this message translates to:
  /// **'Attiva la posizione'**
  String get mapGateOffTitle;

  /// No description provided for @mapGateOffMessage.
  ///
  /// In it, this message translates to:
  /// **'Ci serve per mostrarti i rifiuti vicino a te e per registrare dove si trovano quelli che segnali.'**
  String get mapGateOffMessage;

  /// No description provided for @mapGateOpenSettings.
  ///
  /// In it, this message translates to:
  /// **'Apri le impostazioni'**
  String get mapGateOpenSettings;

  /// No description provided for @mapGateDeniedBadge.
  ///
  /// In it, this message translates to:
  /// **'Permesso mancante'**
  String get mapGateDeniedBadge;

  /// No description provided for @mapGateDeniedTitle.
  ///
  /// In it, this message translates to:
  /// **'Consenti la posizione'**
  String get mapGateDeniedTitle;

  /// No description provided for @mapGateDeniedMessage.
  ///
  /// In it, this message translates to:
  /// **'Per segnalare rifiuti e vedere quelli vicino a te, Trashpotting ha bisogno del permesso di accedere alla tua posizione.'**
  String get mapGateDeniedMessage;

  /// No description provided for @mapGateDeniedAction.
  ///
  /// In it, this message translates to:
  /// **'Consenti accesso'**
  String get mapGateDeniedAction;

  /// No description provided for @mapGateForeverBadge.
  ///
  /// In it, this message translates to:
  /// **'Permesso negato'**
  String get mapGateForeverBadge;

  /// No description provided for @mapGateForeverTitle.
  ///
  /// In it, this message translates to:
  /// **'Riattiva il permesso'**
  String get mapGateForeverTitle;

  /// No description provided for @mapGateForeverMessage.
  ///
  /// In it, this message translates to:
  /// **'Nelle impostazioni dell\'app vai su Autorizzazioni → Posizione e scegli \"Consenti solo mentre usi l\'app\".'**
  String get mapGateForeverMessage;

  /// No description provided for @mapGatePrivacyNote.
  ///
  /// In it, this message translates to:
  /// **'La usiamo solo mentre usi l\'app. Gli altri non vedono mai dove sei.'**
  String get mapGatePrivacyNote;

  /// No description provided for @mapGateSignOut.
  ///
  /// In it, this message translates to:
  /// **'Esci dall\'account'**
  String get mapGateSignOut;

  /// No description provided for @mapSubmittedBadge.
  ///
  /// In it, this message translates to:
  /// **'In attesa di approvazione'**
  String get mapSubmittedBadge;

  /// No description provided for @mapSubmittedTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione inviata!'**
  String get mapSubmittedTitle;

  /// No description provided for @mapSubmittedBody.
  ///
  /// In it, this message translates to:
  /// **'La controlliamo al più presto. Quando viene approvata compare sulla mappa per tutti e chi abita vicino riceve un avviso. Nel frattempo la vedi solo tu, con la clessidra.'**
  String get mapSubmittedBody;

  /// No description provided for @mapSubmittedNoteLead.
  ///
  /// In it, this message translates to:
  /// **'Grazie!'**
  String get mapSubmittedNoteLead;

  /// No description provided for @mapSubmittedNoteText.
  ///
  /// In it, this message translates to:
  /// **'All\'approvazione ricevi {points, plural, =1{1 punto} other{{points} punti}} in classifica.'**
  String mapSubmittedNoteText(int points);

  /// No description provided for @mapBackToMap.
  ///
  /// In it, this message translates to:
  /// **'Torna alla mappa'**
  String get mapBackToMap;

  /// No description provided for @mapReportAnother.
  ///
  /// In it, this message translates to:
  /// **'Segnala un altro trashpot'**
  String get mapReportAnother;

  /// No description provided for @profileLogoutDone.
  ///
  /// In it, this message translates to:
  /// **'Logout effettuato.'**
  String get profileLogoutDone;

  /// No description provided for @profileLogoutFailed.
  ///
  /// In it, this message translates to:
  /// **'Logout non riuscito.'**
  String get profileLogoutFailed;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In it, this message translates to:
  /// **'Foto profilo aggiornata.'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoNotUpdated.
  ///
  /// In it, this message translates to:
  /// **'Foto non aggiornata.'**
  String get profilePhotoNotUpdated;

  /// No description provided for @profileUser.
  ///
  /// In it, this message translates to:
  /// **'Utente'**
  String get profileUser;

  /// No description provided for @profileGuest.
  ///
  /// In it, this message translates to:
  /// **'Ospite'**
  String get profileGuest;

  /// No description provided for @profileTitle.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get profileTitle;

  /// No description provided for @profileSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get profileSettings;

  /// No description provided for @profileEmailVerified.
  ///
  /// In it, this message translates to:
  /// **'Email verificata'**
  String get profileEmailVerified;

  /// No description provided for @profileAdminBadge.
  ///
  /// In it, this message translates to:
  /// **'Admin'**
  String get profileAdminBadge;

  /// No description provided for @profileSignInHint.
  ///
  /// In it, this message translates to:
  /// **'Accedi per salvare segnalazioni e notifiche.'**
  String get profileSignInHint;

  /// No description provided for @profileFirebaseOff.
  ///
  /// In it, this message translates to:
  /// **'Firebase non attivo: vedi strumenti debug.'**
  String get profileFirebaseOff;

  /// No description provided for @profileMyReports.
  ///
  /// In it, this message translates to:
  /// **'Le mie segnalazioni'**
  String get profileMyReports;

  /// No description provided for @profileAdmin.
  ///
  /// In it, this message translates to:
  /// **'Amministrazione'**
  String get profileAdmin;

  /// No description provided for @profileInstallApp.
  ///
  /// In it, this message translates to:
  /// **'Installa l\'app'**
  String get profileInstallApp;

  /// No description provided for @profileInstallAppSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sulla schermata Home del telefono'**
  String get profileInstallAppSubtitle;

  /// No description provided for @profileHelp.
  ///
  /// In it, this message translates to:
  /// **'Aiuto e feedback'**
  String get profileHelp;

  /// No description provided for @profileLogout.
  ///
  /// In it, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileChangePhoto.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto profilo'**
  String get profileChangePhoto;

  /// No description provided for @profileFirstStepsTitle.
  ///
  /// In it, this message translates to:
  /// **'Inizia a fare la differenza'**
  String get profileFirstStepsTitle;

  /// No description provided for @profileFirstStepsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Completa i primi passi e scala la classifica.'**
  String get profileFirstStepsSubtitle;

  /// No description provided for @profileStepVerifyEmail.
  ///
  /// In it, this message translates to:
  /// **'Verifica la tua email'**
  String get profileStepVerifyEmail;

  /// No description provided for @profileStepAccountActive.
  ///
  /// In it, this message translates to:
  /// **'Account attivo'**
  String get profileStepAccountActive;

  /// No description provided for @profileStepOpenLink.
  ///
  /// In it, this message translates to:
  /// **'Apri il link che ti abbiamo inviato'**
  String get profileStepOpenLink;

  /// No description provided for @profileStepFirstReport.
  ///
  /// In it, this message translates to:
  /// **'Fai la prima segnalazione'**
  String get profileStepFirstReport;

  /// No description provided for @profileStepFirstReportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Una foto e la posizione, 10 secondi'**
  String get profileStepFirstReportSubtitle;

  /// No description provided for @profileStepFirstCleanup.
  ///
  /// In it, this message translates to:
  /// **'Completa la prima pulizia'**
  String get profileStepFirstCleanup;

  /// No description provided for @profileStepFirstCleanupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Prendila in carico dalla mappa'**
  String get profileStepFirstCleanupSubtitle;

  /// No description provided for @profileReportNow.
  ///
  /// In it, this message translates to:
  /// **'Segnala ora'**
  String get profileReportNow;

  /// No description provided for @profileStepDoneSemantics.
  ///
  /// In it, this message translates to:
  /// **'{title}: fatto'**
  String profileStepDoneSemantics(String title);

  /// No description provided for @profileStepTodoSemantics.
  ///
  /// In it, this message translates to:
  /// **'{title}: da fare'**
  String profileStepTodoSemantics(String title);

  /// No description provided for @profileStepDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get profileStepDone;

  /// No description provided for @profilePointsBadge.
  ///
  /// In it, this message translates to:
  /// **'+{points} pt'**
  String profilePointsBadge(int points);

  /// No description provided for @profileContribution.
  ///
  /// In it, this message translates to:
  /// **'Il tuo contributo'**
  String get profileContribution;

  /// No description provided for @profileStatReports.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{segnalazione} other{segnalazioni}}'**
  String profileStatReports(int count);

  /// No description provided for @profileStatCleanups.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{pulizia} other{pulizie}}'**
  String profileStatCleanups(int count);

  /// No description provided for @profileStatPoints.
  ///
  /// In it, this message translates to:
  /// **'punti'**
  String get profileStatPoints;

  /// No description provided for @profileStatsUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Statistiche non disponibili'**
  String get profileStatsUnavailable;

  /// No description provided for @profileLbYou.
  ///
  /// In it, this message translates to:
  /// **'Tu'**
  String get profileLbYou;

  /// No description provided for @profileLbYouLower.
  ///
  /// In it, this message translates to:
  /// **'tu'**
  String get profileLbYouLower;

  /// No description provided for @profileLbYouName.
  ///
  /// In it, this message translates to:
  /// **'Tu, {name}'**
  String profileLbYouName(String name);

  /// No description provided for @profileLbUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Classifica non disponibile'**
  String get profileLbUnavailable;

  /// No description provided for @profileLbUnavailableLater.
  ///
  /// In it, this message translates to:
  /// **'Classifica non disponibile. Riprova più tardi.'**
  String get profileLbUnavailableLater;

  /// No description provided for @profileCheckConnection.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione e riprova.'**
  String get profileCheckConnection;

  /// No description provided for @profileLbBeFirst.
  ///
  /// In it, this message translates to:
  /// **'Sii il primo a segnalare!'**
  String get profileLbBeFirst;

  /// No description provided for @profileLbPodiumOpen.
  ///
  /// In it, this message translates to:
  /// **'C\'è ancora posto sul podio!'**
  String get profileLbPodiumOpen;

  /// No description provided for @profileLbPodiumFull.
  ///
  /// In it, this message translates to:
  /// **'Il podio è al completo!'**
  String get profileLbPodiumFull;

  /// No description provided for @profileLbUpdatesEachReport.
  ///
  /// In it, this message translates to:
  /// **'La classifica si aggiorna a ogni segnalazione.'**
  String get profileLbUpdatesEachReport;

  /// No description provided for @profileLbJoinHint.
  ///
  /// In it, this message translates to:
  /// **'Segnala o pulisci una zona per entrare in classifica.'**
  String get profileLbJoinHint;

  /// No description provided for @profileLbNoOthers.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono ancora altri utenti in classifica.'**
  String get profileLbNoOthers;

  /// No description provided for @profileLbLeading.
  ///
  /// In it, this message translates to:
  /// **'Sei in testa, continua così!'**
  String get profileLbLeading;

  /// No description provided for @profileLbFirstReportHint.
  ///
  /// In it, this message translates to:
  /// **'Fai la prima segnalazione per entrare in classifica'**
  String get profileLbFirstReportHint;

  /// No description provided for @profileLbKeepGoing.
  ///
  /// In it, this message translates to:
  /// **'Continua così!'**
  String get profileLbKeepGoing;

  /// No description provided for @profileLbClimbOneReport.
  ///
  /// In it, this message translates to:
  /// **'1 segnalazione e superi {name}'**
  String profileLbClimbOneReport(String name);

  /// No description provided for @profileLbClimbOneCleanup.
  ///
  /// In it, this message translates to:
  /// **'1 pulizia e superi {name}'**
  String profileLbClimbOneCleanup(String name);

  /// No description provided for @profileLbClimbPoints.
  ///
  /// In it, this message translates to:
  /// **'{missing} punti e superi {name}'**
  String profileLbClimbPoints(int missing, String name);

  /// No description provided for @profileLbTitle.
  ///
  /// In it, this message translates to:
  /// **'Classifica'**
  String get profileLbTitle;

  /// No description provided for @profileLbSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Chi ha fatto di più per il territorio'**
  String get profileLbSubtitle;

  /// No description provided for @profileLbRankSemantics.
  ///
  /// In it, this message translates to:
  /// **'{rank}° posto, {name}, {points} punti'**
  String profileLbRankSemantics(int rank, String name, int points);

  /// No description provided for @profileLbReports.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 segnalazione} other{{count} segnalazioni}}'**
  String profileLbReports(int count);

  /// No description provided for @profileLbPointsUnit.
  ///
  /// In it, this message translates to:
  /// **'punti'**
  String get profileLbPointsUnit;

  /// No description provided for @profileLbRankShort.
  ///
  /// In it, this message translates to:
  /// **'{rank}°'**
  String profileLbRankShort(int rank);

  /// No description provided for @profileLbPtUnit.
  ///
  /// In it, this message translates to:
  /// **' pt'**
  String get profileLbPtUnit;

  /// No description provided for @profileLbMyPosition.
  ///
  /// In it, this message translates to:
  /// **'La tua posizione: {rank}°, {points} punti. {hint}'**
  String profileLbMyPosition(int rank, int points, String hint);

  /// No description provided for @profileSettingsNotifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get profileSettingsNotifications;

  /// No description provided for @profileSettingsNearby.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni vicino a me'**
  String get profileSettingsNearby;

  /// No description provided for @profileSettingsNearbySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Al massimo una al giorno, entro 5 km dall\'ultima posizione in cui hai aperto l\'app.'**
  String get profileSettingsNearbySubtitle;

  /// No description provided for @profileSettingsNotificationsNote.
  ///
  /// In it, this message translates to:
  /// **'Ricevi sempre le notifiche quando una tua segnalazione viene ripulita e il giorno prima degli eventi a cui partecipi. Puoi disattivare tutte le notifiche dalle impostazioni di Android.'**
  String get profileSettingsNotificationsNote;

  /// No description provided for @profileThemeSection.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get profileThemeSection;

  /// No description provided for @profileThemeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get profileThemeDark;

  /// No description provided for @profileThemeSystem.
  ///
  /// In it, this message translates to:
  /// **'Automatico (di sistema)'**
  String get profileThemeSystem;

  /// No description provided for @profileAccountDeleted.
  ///
  /// In it, this message translates to:
  /// **'Account eliminato.'**
  String get profileAccountDeleted;

  /// No description provided for @profileAccountDeleteFailed.
  ///
  /// In it, this message translates to:
  /// **'Eliminazione account non riuscita.'**
  String get profileAccountDeleteFailed;

  /// No description provided for @profileAccountSection.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In it, this message translates to:
  /// **'Elimina account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina definitivamente il tuo account'**
  String get profileDeleteAccountSubtitle;

  /// No description provided for @profileDeleteAccountBody.
  ///
  /// In it, this message translates to:
  /// **'Questa azione è irreversibile.\n\nIl tuo account e il tuo posto in classifica verranno eliminati. Le tue segnalazioni rimarranno sulla mappa in forma anonima.\n\nInserisci la password per confermare.'**
  String get profileDeleteAccountBody;

  /// No description provided for @profilePassword.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get profilePassword;

  /// No description provided for @profileShowPassword.
  ///
  /// In it, this message translates to:
  /// **'Mostra password'**
  String get profileShowPassword;

  /// No description provided for @profileHidePassword.
  ///
  /// In it, this message translates to:
  /// **'Nascondi password'**
  String get profileHidePassword;

  /// No description provided for @profileFaqVerifyQ.
  ///
  /// In it, this message translates to:
  /// **'Perché la mia segnalazione non compare subito sulla mappa?'**
  String get profileFaqVerifyQ;

  /// No description provided for @profileFaqVerifyA.
  ///
  /// In it, this message translates to:
  /// **'Ogni nuova segnalazione viene controllata prima di essere pubblicata. Finché è in approvazione la vedi solo tu, con la clessidra; quando viene approvata ricevi il punto e chi abita vicino riceve un avviso.'**
  String get profileFaqVerifyA;

  /// No description provided for @profileFaqStatesQ.
  ///
  /// In it, this message translates to:
  /// **'Cosa significano gli stati di una segnalazione?'**
  String get profileFaqStatesQ;

  /// No description provided for @profileFaqStatesA.
  ///
  /// In it, this message translates to:
  /// **'\"In approvazione\": appena inviata. \"Da pulire\": pubblicata sulla mappa. \"In corso\": qualcuno se ne sta occupando o c\'è un evento in programma. \"Ripulita\": rimossa, con la foto finale. Se più persone indicano che non c\'è più, sparisce dalla mappa.'**
  String get profileFaqStatesA;

  /// No description provided for @profileFaqPointsQ.
  ///
  /// In it, this message translates to:
  /// **'Come guadagno punti in classifica?'**
  String get profileFaqPointsQ;

  /// No description provided for @profileFaqPointsA.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione approvata: 1 punto. Pulizia completata (con la foto finale): 2 punti. Rispondere a \"È ancora lì?\" su una segnalazione vicina: 1 punto.'**
  String get profileFaqPointsA;

  /// No description provided for @profileFaqPhotosQ.
  ///
  /// In it, this message translates to:
  /// **'Chi vede le mie foto?'**
  String get profileFaqPhotosQ;

  /// No description provided for @profileFaqPhotosA.
  ///
  /// In it, this message translates to:
  /// **'Finché la segnalazione è in approvazione, la foto è privata. Dopo l\'approvazione è visibile a chi usa l\'app. Inquadra solo i rifiuti: le foto con volti o targhe riconoscibili non vengono approvate.'**
  String get profileFaqPhotosA;

  /// No description provided for @profileFaqLocationQ.
  ///
  /// In it, this message translates to:
  /// **'Perché serve la posizione?'**
  String get profileFaqLocationQ;

  /// No description provided for @profileFaqLocationA.
  ///
  /// In it, this message translates to:
  /// **'Per mettere la segnalazione nel punto giusto e mostrarti quelle vicino a te. Trovi i dettagli nell\'informativa privacy, qui sotto.'**
  String get profileFaqLocationA;

  /// No description provided for @profileFaqCostQ.
  ///
  /// In it, this message translates to:
  /// **'Quanto costa?'**
  String get profileFaqCostQ;

  /// No description provided for @profileFaqCostA.
  ///
  /// In it, this message translates to:
  /// **'Niente: Trashpotting è gratuita e senza pubblicità.'**
  String get profileFaqCostA;

  /// No description provided for @profileFaqDeleteQ.
  ///
  /// In it, this message translates to:
  /// **'Posso eliminare una mia segnalazione?'**
  String get profileFaqDeleteQ;

  /// No description provided for @profileFaqDeleteA.
  ///
  /// In it, this message translates to:
  /// **'Non direttamente dall\'app: se c\'è un errore, scrivici. Se elimini il tuo account (Profilo → Impostazioni → Elimina account), le tue segnalazioni restano sulla mappa in forma anonima.'**
  String get profileFaqDeleteA;

  /// No description provided for @profileFeedbackSubject.
  ///
  /// In it, this message translates to:
  /// **'Feedback Trashpotting'**
  String get profileFeedbackSubject;

  /// No description provided for @profileFeedbackBody.
  ///
  /// In it, this message translates to:
  /// **'\n\n---\nVersione app: {version}\nID utente: {uid}'**
  String profileFeedbackBody(String version, String uid);

  /// No description provided for @profileNoMailApp.
  ///
  /// In it, this message translates to:
  /// **'Nessuna app di posta trovata. Scrivici a {email}'**
  String profileNoMailApp(String email);

  /// No description provided for @profileFaqSection.
  ///
  /// In it, this message translates to:
  /// **'Domande frequenti'**
  String get profileFaqSection;

  /// No description provided for @profileContactsSection.
  ///
  /// In it, this message translates to:
  /// **'Contatti e documenti'**
  String get profileContactsSection;

  /// No description provided for @profileWriteToUs.
  ///
  /// In it, this message translates to:
  /// **'Scrivici'**
  String get profileWriteToUs;

  /// No description provided for @profileWriteToUsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Dubbi, problemi o idee'**
  String get profileWriteToUsSubtitle;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In it, this message translates to:
  /// **'Informativa privacy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileTerms.
  ///
  /// In it, this message translates to:
  /// **'Termini d\'uso'**
  String get profileTerms;

  /// No description provided for @adminTitle.
  ///
  /// In it, this message translates to:
  /// **'Amministrazione'**
  String get adminTitle;

  /// No description provided for @adminNewReports.
  ///
  /// In it, this message translates to:
  /// **'Nuove segnalazioni'**
  String get adminNewReports;

  /// No description provided for @adminToApprove.
  ///
  /// In it, this message translates to:
  /// **'Da approvare'**
  String get adminToApprove;

  /// No description provided for @adminToApproveSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Foto e dettagli da controllare'**
  String get adminToApproveSubtitle;

  /// No description provided for @adminPendingCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna in attesa} =1{1 in attesa} other{{count} in attesa}}'**
  String adminPendingCount(int count);

  /// No description provided for @adminLists.
  ///
  /// In it, this message translates to:
  /// **'Elenchi'**
  String get adminLists;

  /// No description provided for @adminAllTrashpots.
  ///
  /// In it, this message translates to:
  /// **'Tutti i trashpot'**
  String get adminAllTrashpots;

  /// No description provided for @adminAllTrashpotsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Dal più recente, con filtri per stato'**
  String get adminAllTrashpotsSubtitle;

  /// No description provided for @adminUsers.
  ///
  /// In it, this message translates to:
  /// **'Utenti'**
  String get adminUsers;

  /// No description provided for @adminUsersSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Email, punti, segnalazioni, blocco'**
  String get adminUsersSubtitle;

  /// No description provided for @adminModeration.
  ///
  /// In it, this message translates to:
  /// **'Moderazione'**
  String get adminModeration;

  /// No description provided for @adminModerationTile.
  ///
  /// In it, this message translates to:
  /// **'Contenuti e utenti bloccati'**
  String get adminModerationTile;

  /// No description provided for @adminModerationTileSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Segnalati dagli utenti, spariti, bloccati'**
  String get adminModerationTileSubtitle;

  /// No description provided for @adminPushOn.
  ///
  /// In it, this message translates to:
  /// **'Notifiche attive su questo dispositivo.'**
  String get adminPushOn;

  /// No description provided for @adminPushBlocked.
  ///
  /// In it, this message translates to:
  /// **'Il browser ha bloccato le notifiche: riattivale dalle impostazioni del sito.'**
  String get adminPushBlocked;

  /// No description provided for @adminPushUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Notifiche non disponibili qui. Su iPhone aggiungi prima l\'app alla schermata Home.'**
  String get adminPushUnavailable;

  /// No description provided for @adminPushTile.
  ///
  /// In it, this message translates to:
  /// **'Avvisi su questo dispositivo'**
  String get adminPushTile;

  /// No description provided for @adminPushChecking.
  ///
  /// In it, this message translates to:
  /// **'Controllo in corso…'**
  String get adminPushChecking;

  /// No description provided for @adminPushTileOn.
  ///
  /// In it, this message translates to:
  /// **'Attivi: ti avvisiamo a ogni nuova segnalazione'**
  String get adminPushTileOn;

  /// No description provided for @adminPushTileBlocked.
  ///
  /// In it, this message translates to:
  /// **'Bloccati dal browser: riattivali dal sito'**
  String get adminPushTileBlocked;

  /// No description provided for @adminPushTileOff.
  ///
  /// In it, this message translates to:
  /// **'Tocca per ricevere un avviso a ogni segnalazione'**
  String get adminPushTileOff;

  /// No description provided for @adminPushTileUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Non disponibili in questo browser'**
  String get adminPushTileUnsupported;

  /// No description provided for @adminQueueUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Coda non disponibile'**
  String get adminQueueUnavailable;

  /// No description provided for @adminNothingToApprove.
  ///
  /// In it, this message translates to:
  /// **'Niente da approvare'**
  String get adminNothingToApprove;

  /// No description provided for @adminNothingToApproveMessage.
  ///
  /// In it, this message translates to:
  /// **'Le nuove segnalazioni compaiono qui.'**
  String get adminNothingToApproveMessage;

  /// No description provided for @adminDeletedAccount.
  ///
  /// In it, this message translates to:
  /// **'account eliminato'**
  String get adminDeletedAccount;

  /// No description provided for @adminAuthor.
  ///
  /// In it, this message translates to:
  /// **'Autore: {name}'**
  String adminAuthor(String name);

  /// No description provided for @adminReject.
  ///
  /// In it, this message translates to:
  /// **'Rifiuta'**
  String get adminReject;

  /// No description provided for @adminApprove.
  ///
  /// In it, this message translates to:
  /// **'Approva'**
  String get adminApprove;

  /// No description provided for @adminNoUsers.
  ///
  /// In it, this message translates to:
  /// **'Nessun utente'**
  String get adminNoUsers;

  /// No description provided for @adminNoUsersMessage.
  ///
  /// In it, this message translates to:
  /// **'Gli iscritti compaiono qui.'**
  String get adminNoUsersMessage;

  /// No description provided for @adminUserUnblocked.
  ///
  /// In it, this message translates to:
  /// **'{name} sbloccato.'**
  String adminUserUnblocked(String name);

  /// No description provided for @adminUserJoined.
  ///
  /// In it, this message translates to:
  /// **'Iscritto il {date}'**
  String adminUserJoined(String date);

  /// No description provided for @adminUserLastSignIn.
  ///
  /// In it, this message translates to:
  /// **'ultimo accesso {date}'**
  String adminUserLastSignIn(String date);

  /// No description provided for @profilePointsShort.
  ///
  /// In it, this message translates to:
  /// **'{points} pt'**
  String profilePointsShort(int points);

  /// No description provided for @adminEmailToVerify.
  ///
  /// In it, this message translates to:
  /// **'Email da verificare'**
  String get adminEmailToVerify;

  /// No description provided for @adminBlocked.
  ///
  /// In it, this message translates to:
  /// **'Bloccato'**
  String get adminBlocked;

  /// No description provided for @adminUnblock.
  ///
  /// In it, this message translates to:
  /// **'Sblocca'**
  String get adminUnblock;

  /// No description provided for @adminBlock.
  ///
  /// In it, this message translates to:
  /// **'Blocca'**
  String get adminBlock;

  /// No description provided for @adminFilterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get adminFilterAll;

  /// No description provided for @adminFilterPending.
  ///
  /// In it, this message translates to:
  /// **'In approvazione'**
  String get adminFilterPending;

  /// No description provided for @adminFilterToClean.
  ///
  /// In it, this message translates to:
  /// **'Da pulire'**
  String get adminFilterToClean;

  /// No description provided for @adminFilterInProgress.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get adminFilterInProgress;

  /// No description provided for @adminFilterEvent.
  ///
  /// In it, this message translates to:
  /// **'Evento'**
  String get adminFilterEvent;

  /// No description provided for @adminFilterCleaned.
  ///
  /// In it, this message translates to:
  /// **'Pulite'**
  String get adminFilterCleaned;

  /// No description provided for @adminFilterGone.
  ///
  /// In it, this message translates to:
  /// **'Sparite'**
  String get adminFilterGone;

  /// No description provided for @adminNoReports.
  ///
  /// In it, this message translates to:
  /// **'Nessuna segnalazione'**
  String get adminNoReports;

  /// No description provided for @adminNoReportsForFilter.
  ///
  /// In it, this message translates to:
  /// **'Con questo filtro non c\'è niente.'**
  String get adminNoReportsForFilter;

  /// No description provided for @adminTabFlagged.
  ///
  /// In it, this message translates to:
  /// **'Segnalati'**
  String get adminTabFlagged;

  /// No description provided for @adminTabGone.
  ///
  /// In it, this message translates to:
  /// **'Sparite'**
  String get adminTabGone;

  /// No description provided for @adminTabBlocked.
  ///
  /// In it, this message translates to:
  /// **'Bloccati'**
  String get adminTabBlocked;

  /// No description provided for @adminLoadReportsError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le segnalazioni.'**
  String get adminLoadReportsError;

  /// No description provided for @adminNoFlags.
  ///
  /// In it, this message translates to:
  /// **'Nessun contenuto da controllare.'**
  String get adminNoFlags;

  /// No description provided for @adminReportAlreadyRemoved.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione già rimossa'**
  String get adminReportAlreadyRemoved;

  /// No description provided for @adminOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri'**
  String get adminOpen;

  /// No description provided for @adminFlagsArchived.
  ///
  /// In it, this message translates to:
  /// **'Segnalazioni archiviate.'**
  String get adminFlagsArchived;

  /// No description provided for @adminArchive.
  ///
  /// In it, this message translates to:
  /// **'Archivia'**
  String get adminArchive;

  /// No description provided for @adminIgnore.
  ///
  /// In it, this message translates to:
  /// **'Ignora'**
  String get adminIgnore;

  /// No description provided for @adminRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get adminRemove;

  /// No description provided for @adminBlockAuthor.
  ///
  /// In it, this message translates to:
  /// **'Blocca autore'**
  String get adminBlockAuthor;

  /// No description provided for @adminNoGone.
  ///
  /// In it, this message translates to:
  /// **'Nessuna segnalazione sparita.'**
  String get adminNoGone;

  /// No description provided for @adminGoneVotes.
  ///
  /// In it, this message translates to:
  /// **'{gone} \"non c\'è più\" · {confirmations} conferme'**
  String adminGoneVotes(int gone, int confirmations);

  /// No description provided for @adminReportRestored.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione rimessa sulla mappa.'**
  String get adminReportRestored;

  /// No description provided for @adminRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get adminRestore;

  /// No description provided for @adminLoadBlockedError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare gli utenti bloccati.'**
  String get adminLoadBlockedError;

  /// No description provided for @adminNoBlocked.
  ///
  /// In it, this message translates to:
  /// **'Nessun utente bloccato.'**
  String get adminNoBlocked;

  /// No description provided for @adminBlockedOn.
  ///
  /// In it, this message translates to:
  /// **'Bloccato il {date}'**
  String adminBlockedOn(String date);

  /// No description provided for @adminFlagReasonInappropriate.
  ///
  /// In it, this message translates to:
  /// **'Foto o testo inappropriati'**
  String get adminFlagReasonInappropriate;

  /// No description provided for @adminFlagReasonSpam.
  ///
  /// In it, this message translates to:
  /// **'Spam o segnalazione falsa'**
  String get adminFlagReasonSpam;

  /// No description provided for @adminReasonRecognizable.
  ///
  /// In it, this message translates to:
  /// **'Persone o targhe riconoscibili'**
  String get adminReasonRecognizable;

  /// No description provided for @adminFlagReasonPersonalData.
  ///
  /// In it, this message translates to:
  /// **'Altri dati personali visibili'**
  String get adminFlagReasonPersonalData;

  /// No description provided for @adminFlagReasonOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get adminFlagReasonOther;

  /// No description provided for @adminRemoveReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Rimuovere la segnalazione?'**
  String get adminRemoveReportTitle;

  /// No description provided for @adminRemoveReportMessage.
  ///
  /// In it, this message translates to:
  /// **'Sparirà dalla mappa per tutti e le sue foto verranno eliminate. Una copia resta nell\'archivio di moderazione.'**
  String get adminRemoveReportMessage;

  /// No description provided for @adminReportRemoved.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione rimossa.'**
  String get adminReportRemoved;

  /// No description provided for @adminCantBlockSelf.
  ///
  /// In it, this message translates to:
  /// **'Non puoi bloccare il tuo account.'**
  String get adminCantBlockSelf;

  /// No description provided for @adminBlockAuthorTitle.
  ///
  /// In it, this message translates to:
  /// **'Bloccare l\'autore?'**
  String get adminBlockAuthorTitle;

  /// No description provided for @adminBlockAuthorMessage.
  ///
  /// In it, this message translates to:
  /// **'Non potrà più pubblicare segnalazioni, partecipare alle pulizie né guadagnare punti. Puoi sbloccarlo in qualsiasi momento da Amministrazione → Moderazione → Bloccati.'**
  String get adminBlockAuthorMessage;

  /// No description provided for @adminUserBlocked.
  ///
  /// In it, this message translates to:
  /// **'Utente bloccato.'**
  String get adminUserBlocked;

  /// No description provided for @adminAlreadyFlagged.
  ///
  /// In it, this message translates to:
  /// **'Hai già segnalato questo contenuto. Grazie!'**
  String get adminAlreadyFlagged;

  /// No description provided for @adminFlagSent.
  ///
  /// In it, this message translates to:
  /// **'Grazie, un moderatore controllerà il contenuto.'**
  String get adminFlagSent;

  /// No description provided for @adminFlagTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnala contenuto'**
  String get adminFlagTitle;

  /// No description provided for @adminFlagDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli (facoltativo)'**
  String get adminFlagDetails;

  /// No description provided for @adminSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get adminSend;

  /// No description provided for @adminRejectReasonNoTrash.
  ///
  /// In it, this message translates to:
  /// **'La foto non mostra rifiuti'**
  String get adminRejectReasonNoTrash;

  /// No description provided for @adminRejectReasonUnsuitable.
  ///
  /// In it, this message translates to:
  /// **'Foto inadatta'**
  String get adminRejectReasonUnsuitable;

  /// No description provided for @adminRejectReasonDuplicate.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione doppia'**
  String get adminRejectReasonDuplicate;

  /// No description provided for @adminReportApproved.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione approvata: ora la vedono tutti.'**
  String get adminReportApproved;

  /// No description provided for @adminReportRejected.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione rifiutata.'**
  String get adminReportRejected;

  /// No description provided for @adminRejectTitle.
  ///
  /// In it, this message translates to:
  /// **'Rifiutare la segnalazione?'**
  String get adminRejectTitle;

  /// No description provided for @adminRejectMessage.
  ///
  /// In it, this message translates to:
  /// **'Verrà eliminata con la foto. L\'autore riceverà una notifica con il motivo.'**
  String get adminRejectMessage;

  /// No description provided for @profileOperationFailed.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita.'**
  String get profileOperationFailed;

  /// No description provided for @profileListUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Elenco non disponibile'**
  String get profileListUnavailable;

  /// No description provided for @profileLoadMore.
  ///
  /// In it, this message translates to:
  /// **'Carica altri'**
  String get profileLoadMore;

  /// No description provided for @profileLoadingInProgress.
  ///
  /// In it, this message translates to:
  /// **'Caricamento in corso'**
  String get profileLoadingInProgress;

  /// No description provided for @profileButtonBusy.
  ///
  /// In it, this message translates to:
  /// **'{label}, in corso'**
  String profileButtonBusy(String label);

  /// No description provided for @profileSuperadminBadge.
  ///
  /// In it, this message translates to:
  /// **'Superadmin'**
  String get profileSuperadminBadge;

  /// No description provided for @adminUsersSubtitleAdmin.
  ///
  /// In it, this message translates to:
  /// **'Punti, segnalazioni, blocco'**
  String get adminUsersSubtitleAdmin;

  /// No description provided for @adminUsersSubtitleSuper.
  ///
  /// In it, this message translates to:
  /// **'Email, punti, segnalazioni, blocco, ruoli'**
  String get adminUsersSubtitleSuper;

  /// No description provided for @adminMakeAdmin.
  ///
  /// In it, this message translates to:
  /// **'Rendi admin'**
  String get adminMakeAdmin;

  /// No description provided for @adminRevokeAdmin.
  ///
  /// In it, this message translates to:
  /// **'Revoca admin'**
  String get adminRevokeAdmin;

  /// No description provided for @adminMakeAdminTitle.
  ///
  /// In it, this message translates to:
  /// **'Rendere admin {name}?'**
  String adminMakeAdminTitle(String name);

  /// No description provided for @adminMakeAdminMessage.
  ///
  /// In it, this message translates to:
  /// **'Potrà approvare e rifiutare le segnalazioni, eliminare e ripristinare trashpot e bloccare gli utenti. Non vedrà le email degli utenti e non potrà gestire gli altri admin.'**
  String get adminMakeAdminMessage;

  /// No description provided for @adminRevokeAdminTitle.
  ///
  /// In it, this message translates to:
  /// **'Revocare il ruolo di admin a {name}?'**
  String adminRevokeAdminTitle(String name);

  /// No description provided for @adminRevokeAdminMessage.
  ///
  /// In it, this message translates to:
  /// **'Perderà subito i poteri di admin. Le azioni già fatte restano nel registro.'**
  String get adminRevokeAdminMessage;

  /// No description provided for @adminRoleGranted.
  ///
  /// In it, this message translates to:
  /// **'{name} ora è admin.'**
  String adminRoleGranted(String name);

  /// No description provided for @adminRoleRevoked.
  ///
  /// In it, this message translates to:
  /// **'{name} non è più admin.'**
  String adminRoleRevoked(String name);

  /// No description provided for @adminSuperadminTag.
  ///
  /// In it, this message translates to:
  /// **'Superadmin'**
  String get adminSuperadminTag;

  /// No description provided for @adminLog.
  ///
  /// In it, this message translates to:
  /// **'Registro azioni'**
  String get adminLog;

  /// No description provided for @adminLogSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa hanno fatto gli admin'**
  String get adminLogSubtitle;

  /// No description provided for @adminLogEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna azione'**
  String get adminLogEmpty;

  /// No description provided for @adminLogEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Qui compariranno approvazioni, rimozioni, blocchi e nomine degli admin.'**
  String get adminLogEmptyMessage;

  /// No description provided for @adminLogSomeone.
  ///
  /// In it, this message translates to:
  /// **'Un admin'**
  String get adminLogSomeone;

  /// No description provided for @adminLogApprove.
  ///
  /// In it, this message translates to:
  /// **'ha approvato'**
  String get adminLogApprove;

  /// No description provided for @adminLogReject.
  ///
  /// In it, this message translates to:
  /// **'ha rifiutato'**
  String get adminLogReject;

  /// No description provided for @adminLogRemove.
  ///
  /// In it, this message translates to:
  /// **'ha eliminato'**
  String get adminLogRemove;

  /// No description provided for @adminLogRestore.
  ///
  /// In it, this message translates to:
  /// **'ha ripristinato'**
  String get adminLogRestore;

  /// No description provided for @adminLogBlock.
  ///
  /// In it, this message translates to:
  /// **'ha bloccato'**
  String get adminLogBlock;

  /// No description provided for @adminLogUnblock.
  ///
  /// In it, this message translates to:
  /// **'ha sbloccato'**
  String get adminLogUnblock;

  /// No description provided for @adminLogGrantAdmin.
  ///
  /// In it, this message translates to:
  /// **'ha nominato admin'**
  String get adminLogGrantAdmin;

  /// No description provided for @adminLogRevokeAdmin.
  ///
  /// In it, this message translates to:
  /// **'ha revocato il ruolo di admin a'**
  String get adminLogRevokeAdmin;

  /// No description provided for @adminLogUnknown.
  ///
  /// In it, this message translates to:
  /// **'ha fatto un\'azione su'**
  String get adminLogUnknown;

  /// No description provided for @adminLogReason.
  ///
  /// In it, this message translates to:
  /// **'Motivo: {reason}'**
  String adminLogReason(String reason);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
