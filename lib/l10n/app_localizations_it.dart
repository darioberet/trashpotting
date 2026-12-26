// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get authIntro1Title =>
      'Hai visto dei rifiuti?\nSegnalali in 10 secondi';

  @override
  String get authIntro1Body =>
      'Una foto, la posizione e il gioco è fatto: la segnalazione compare sulla mappa per tutti.';

  @override
  String get authIntro2Title => 'Ripuliamo insieme';

  @override
  String get authIntro2Body =>
      'Prendi in carico una zona o organizza una pulizia con le persone vicino a te.';

  @override
  String get authIntro3Title => 'Ogni gesto conta\n(e fa punti)';

  @override
  String get authIntro3Body =>
      '1 punto per ogni segnalazione, 2 per ogni pulizia completata. Scala la classifica del tuo territorio!';

  @override
  String get authOnboardingSaveError => 'Impossibile completare il profilo.';

  @override
  String get authSkip => 'Salta';

  @override
  String get authSkipForNow => 'Salta per ora';

  @override
  String get authLocationTitle => 'Ci serve la tua posizione';

  @override
  String get authLocationBody =>
      'Per mostrarti i rifiuti vicino a te e registrare dove si trovano quelli che segnali. La usiamo solo mentre usi l\'app, e gli altri utenti non vedono dove sei.';

  @override
  String get authModeSelf => 'Me ne occupo io';

  @override
  String get authModeGroupEvent => 'Evento di gruppo';

  @override
  String get authPointsReport => 'segnalazione';

  @override
  String get authPointsCleanup => 'pulizia';

  @override
  String get authPointsShort => 'pt';

  @override
  String get authChangePhoto => 'Cambia foto profilo';

  @override
  String get authAddPhoto => 'Aggiungi foto profilo';

  @override
  String get authProfileTitle => 'Come ti chiamiamo?';

  @override
  String get authProfileBody =>
      'Scegli un username e, se vuoi, una foto. È quello che vedranno gli altri in classifica. Puoi cambiarli quando vuoi.';

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authUsernameHint => 'Es. Carletto';

  @override
  String get authOnLeaderboard => 'In classifica';

  @override
  String get authUserFallback => 'Utente';

  @override
  String authPageOf(int page, int count) {
    return 'Pagina $page di $count';
  }

  @override
  String get authAllowLocation => 'Consenti la posizione';

  @override
  String get authStart => 'Inizia';

  @override
  String get authNext => 'Avanti';

  @override
  String get authResetTitle => 'Recupero password';

  @override
  String get authResetBody =>
      'Inserisci la tua email. Riceverai un link per reimpostare la password.';

  @override
  String get authEmailHint => 'nome@esempio.it';

  @override
  String authResetSent(String email) {
    return 'Email di recupero inviata a $email.';
  }

  @override
  String get authResetFailed => 'Invio email di recupero non riuscito.';

  @override
  String get authSend => 'Invia';

  @override
  String get authBackendUnavailable =>
      'Backend non disponibile: verifica Firebase e riprova.';

  @override
  String get authLoginDone => 'Login effettuato.';

  @override
  String get authLoginFailed => 'Login non riuscito.';

  @override
  String get authWelcomeBack => 'Bentornato';

  @override
  String get authLoginSubtitle => 'Accedi per continuare a fare la differenza';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Mostra password';

  @override
  String get authHidePassword => 'Nascondi password';

  @override
  String get authForgotPassword => 'Password dimenticata?';

  @override
  String get authFirebaseUnavailable =>
      'Firebase non disponibile. Controlla la configurazione.';

  @override
  String get authLogIn => 'Accedi';

  @override
  String get authNoAccount => 'Non hai un account?';

  @override
  String get authSignUp => 'Registrati';

  @override
  String get authAboutLink => 'Cos\'è Trashpotting';

  @override
  String get authPrivacyLink => 'Privacy';

  @override
  String get authTermsLink => 'Termini d\'uso';

  @override
  String get authHeroReport => 'Segnala';

  @override
  String get authHeroClean => 'Pulisci';

  @override
  String get authHeroPoints => 'Fai punti';

  @override
  String get authConfirmPassword => 'Conferma password';

  @override
  String get authPasswordsDontMatch => 'Le password non coincidono';

  @override
  String get authRegisterDone =>
      'Registrazione completata. Controlla la tua email.';

  @override
  String get authRegisterFailed => 'Registrazione non riuscita.';

  @override
  String get authBackToLogin => 'Torna al login';

  @override
  String get authRegisterHeader => 'Registrazione';

  @override
  String get authCreateAccount => 'Crea il tuo account';

  @override
  String get authRegisterSubtitle =>
      'Dopo la registrazione dovrai verificare la tua email.';

  @override
  String get authUsernameOptional => 'Username (opzionale)';

  @override
  String get authTermsRequired =>
      'Per registrarti devi accettare termini e privacy';

  @override
  String get authRegistering => 'Registrazione in corso…';

  @override
  String get authHaveAccount => 'Hai già un account?';

  @override
  String get authEveryActionCounts => 'Ogni gesto conta';

  @override
  String get authPasswordWeak => 'Password debole';

  @override
  String get authPasswordFair => 'Password discreta';

  @override
  String get authPasswordGood => 'Password buona';

  @override
  String get authPasswordGreat => 'Password ottima';

  @override
  String get authTermsPrefix => 'Ho almeno 14 anni, ho letto e accetto i ';

  @override
  String get authTermsAnd => ' e l\'';

  @override
  String get authPrivacyPolicyLink => 'Informativa privacy';

  @override
  String get authTermsSuffix => '.';

  @override
  String get authEmailNotVerifiedYet => 'Email non ancora verificata.';

  @override
  String get authVerificationResent => 'Email di verifica inviata di nuovo.';

  @override
  String get authVerificationSendFailed =>
      'Impossibile inviare l\'email di verifica.';

  @override
  String get authLastStep => 'Ultimo passo';

  @override
  String get authVerifyEmailTitle => 'Verifica la tua email';

  @override
  String get authVerifyEmailBody =>
      'Ti abbiamo inviato un link di verifica. Aprilo per attivare il tuo account.';

  @override
  String authVerifyEmailBodyTo(String email) {
    return 'Abbiamo inviato un link di verifica a $email. Aprilo per attivare il tuo account.';
  }

  @override
  String get authVerifyEmailSpamHint =>
      'Non la trovi? Controlla anche la cartella spam o promozioni.';

  @override
  String get authVerifying => 'Verifica in corso…';

  @override
  String get authIVerified => 'Ho verificato la mia email';

  @override
  String get authSending => 'Invio in corso…';

  @override
  String get authResendEmail => 'Reinvia email';

  @override
  String get authEnterEmail => 'Inserisci email';

  @override
  String get authInvalidEmail => 'Email non valida';

  @override
  String get authEnterPassword => 'Inserisci password';

  @override
  String get authMin6Chars => 'Minimo 6 caratteri';

  @override
  String get authErrGeneric => 'Si e verificato un errore.';

  @override
  String get authErrWrongCredentials => 'Email o password non corretti.';

  @override
  String get authErrWrongPassword => 'Password errata.';

  @override
  String get authErrEmailInUse => 'Email già in uso. Prova ad accedere.';

  @override
  String get authErrInvalidEmail => 'Formato email non valido.';

  @override
  String get authErrWeakPassword =>
      'Password troppo debole. Usa almeno 6 caratteri.';

  @override
  String get authErrUserDisabled =>
      'Account disabilitato. Contatta il supporto.';

  @override
  String get authErrOperationNotAllowed =>
      'Accesso non consentito. Verifica la configurazione Firebase Auth.';

  @override
  String get authErrNetwork =>
      'Problema di rete. Controlla la connessione e riprova.';

  @override
  String get authErrTooManyRequests =>
      'Troppi tentativi. Attendi qualche minuto e riprova.';

  @override
  String get authErrAuthGeneric => 'Errore di autenticazione. Riprova.';

  @override
  String get authErrStorageNotFound =>
      'Upload foto non riuscito: Firebase Storage non trova la destinazione. Verifica che il bucket esista e sia attivo nel progetto Firebase.';

  @override
  String get authErrStorageUnauthenticated =>
      'Upload foto non autorizzato: App Check o autenticazione Firebase non sono configurati correttamente.';

  @override
  String get authErrStoragePermission =>
      'Permessi insufficienti per caricare la foto. Controlla le regole di Firebase Storage.';

  @override
  String get authErrStorageRetry =>
      'Upload foto interrotto dalla rete o dal server. Riprova.';

  @override
  String get authErrStorageGeneric => 'Errore Firebase Storage. Riprova.';

  @override
  String get authErrPermissionDenied =>
      'Permessi insufficienti per completare l operazione.';

  @override
  String get authErrUnavailable =>
      'Servizio temporaneamente non disponibile. Riprova tra poco.';

  @override
  String get authErrFailedPrecondition =>
      'Configurazione incompleta del backend. Controlla indici e regole.';

  @override
  String get authErrFirebaseGeneric => 'Errore Firebase. Riprova.';

  @override
  String authErrTimeout(String message) {
    return '$message L\'operazione ha impiegato troppo tempo: controlla connessione e GPS e riprova.';
  }

  @override
  String get authErrOperationFailed => 'Operazione non riuscita.';

  @override
  String get authBlockedBadge => 'Account sospeso';

  @override
  String get authBlockedTitle => 'Il tuo account è sospeso';

  @override
  String get authBlockedBody =>
      'Un moderatore ha sospeso il tuo account per violazione delle regole della community. Non puoi pubblicare segnalazioni né partecipare alle pulizie.';

  @override
  String get authBlockedMistake => 'Pensi che sia un errore?';

  @override
  String authBlockedContact(String email) {
    return 'Scrivici a $email';
  }

  @override
  String get authSignOut => 'Esci dall\'account';

  @override
  String get authInstallTitle => 'Installa Trashpotting';

  @override
  String get authInstallBannerBody =>
      'Aprila dalla schermata Home, come un\'app.';

  @override
  String get authInstall => 'Installa';

  @override
  String get authNotNow => 'Non ora';

  @override
  String get authInstallIos1 => 'Tocca Condividi nella barra del browser.';

  @override
  String get authInstallIos2 => 'Scegli \"Aggiungi alla schermata Home\".';

  @override
  String get authInstallIos3 =>
      'Tocca \"Aggiungi\": l\'icona compare tra le app.';

  @override
  String get authInstallAndroid1 =>
      'Apri il menu del browser (in alto a destra).';

  @override
  String get authInstallAndroid2 =>
      'Scegli \"Installa app\" o \"Aggiungi a schermata Home\".';

  @override
  String get authInstallAndroid3 => 'Conferma: l\'icona compare tra le app.';

  @override
  String get authInstallSheetBody =>
      'Tre passi e la trovi sulla schermata Home, come le altre app.';

  @override
  String get authGotIt => 'Ho capito';

  @override
  String get authPageNotFound => 'Pagina non trovata';

  @override
  String get authGoToMap => 'Vai alla mappa';

  @override
  String get authErrTooManyEmails =>
      'Ti abbiamo appena mandato una mail: aspetta un minuto e controlla anche nello spam.';

  @override
  String get langAuto => 'Automatica (lingua del telefono)';

  @override
  String get langItalian => 'Italiano';

  @override
  String get langEnglish => 'English';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonOk => 'OK';

  @override
  String get commonContinue => 'Continua';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonNo => 'No';

  @override
  String get commonLoading => 'Caricamento…';

  @override
  String get commonGenericError => 'Qualcosa è andato storto. Riprova.';

  @override
  String get commonNetworkError =>
      'Connessione assente. Controlla la rete e riprova.';

  @override
  String get detailVoteFailed => 'Voto non registrato.';

  @override
  String detailShareText(String status, String title, String address) {
    return 'Segnalazione Trashpotting — $status\n$title\n$address';
  }

  @override
  String detailShareEvent(String when, String address) {
    return 'Vieni a ripulire con me! Pulizia di gruppo $when\n$address';
  }

  @override
  String get detailLoginRequired =>
      'Devi effettuare il login per modificare il report.';

  @override
  String get detailActionFailed => 'Operazione non riuscita.';

  @override
  String get detailPickFutureTime => 'Scegli un orario futuro per l\'evento.';

  @override
  String get detailTakeFinalPhoto => 'Scatta foto finale';

  @override
  String get detailNetworkError => 'Errore di rete. Controlla la connessione.';

  @override
  String get detailUnavailable => 'Segnalazione non disponibile o eliminata.';

  @override
  String get detailPendingHidden =>
      'Segnalazione in fase di approvazione.\nSarà visibile a tutti appena verrà controllata.';

  @override
  String get detailPendingAdminNote =>
      'In attesa di approvazione. Controlla la foto: se è adatta approvala, altrimenti rifiutala.';

  @override
  String get detailPendingOwnerNote =>
      'In attesa di approvazione: la vedranno tutti appena un admin l\'avrà controllata. Il punto arriva allora.';

  @override
  String get detailGoneNote =>
      'Più persone sul posto hanno indicato che questo rifiuto non c\'è più.';

  @override
  String get detailCleaningOwnNote =>
      'Stai pulendo questa zona. Quando hai finito, scatta la foto finale.';

  @override
  String detailCleaningByNote(String name) {
    return 'Pulizia in corso da parte di $name.';
  }

  @override
  String get detailShare => 'Condividi';

  @override
  String get detailGoBack => 'Torna indietro';

  @override
  String detailCleanedBy(String name) {
    return 'Pulita da $name';
  }

  @override
  String get detailThanksArea => 'Grazie! Questa zona è di nuovo pulita.';

  @override
  String detailThanksPlace(String place) {
    return 'Grazie! $place è di nuovo pulita.';
  }

  @override
  String detailPointsBadge(int points) {
    return '+$points pt';
  }

  @override
  String get detailUnitMinutes => 'min';

  @override
  String detailUnitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ore',
      one: 'ora',
    );
    return '$_temp0';
  }

  @override
  String detailUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get detailFromYou => 'da te';

  @override
  String get detailToCleanIt => 'per pulirla';

  @override
  String get detailAgo => 'fa';

  @override
  String detailAgoBy(String name) {
    return 'fa, da $name';
  }

  @override
  String detailConfirmations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'conferme',
      one: 'conferma',
    );
    return '$_temp0';
  }

  @override
  String get detailParkingNearby => 'Parcheggio vicino';

  @override
  String get detailNoParkingNearby => 'Niente parcheggio vicino';

  @override
  String get detailCleanupInfoTitle => 'Per pulirla';

  @override
  String get detailOpenOnMap => 'Apri su mappa';

  @override
  String get detailCreateEvent => 'Crea evento';

  @override
  String get detailWantToClean => 'Voglio pulire';

  @override
  String get detailStartCleanup => 'Inizia la pulizia';

  @override
  String get detailJoinEvent => 'Partecipa all\'evento';

  @override
  String get detailMarkCleaned => 'Segna come pulita';

  @override
  String get detailReject => 'Rifiuta';

  @override
  String get detailApprove => 'Approva';

  @override
  String get detailFlagContent => 'Segnala contenuto';

  @override
  String get detailRemoveReport => 'Rimuovi segnalazione';

  @override
  String get detailBlockAuthor => 'Blocca autore';

  @override
  String get detailMoreOptions => 'Altre opzioni';

  @override
  String get detailPhotoBefore => 'Prima';

  @override
  String get detailPhotoAfter => 'Dopo';

  @override
  String detailPhotoSemantics(String label) {
    return 'Foto $label';
  }

  @override
  String get detailImageUnavailable => 'Immagine non disponibile';

  @override
  String detailTodayAt(String time) {
    return 'oggi, $time';
  }

  @override
  String detailYesterdayAt(String time) {
    return 'ieri, $time';
  }

  @override
  String get detailStepToClean => 'Da pulire';

  @override
  String get detailStepReported => 'Segnalata';

  @override
  String get detailStepEvent => 'Evento';

  @override
  String get detailStepInProgress => 'In corso';

  @override
  String get detailStepCleaned => 'Pulita';

  @override
  String detailStatusSemantics(String status) {
    return 'Stato: $status';
  }

  @override
  String get detailVoteWaitGps =>
      'Attendi la posizione GPS per poter rispondere.';

  @override
  String detailVoteTooFar(int radius, String distance) {
    return 'Avvicinati per rispondere: devi essere entro $radius m (ora sei a $distance).';
  }

  @override
  String get detailVoteTitle => 'È ancora lì?';

  @override
  String get detailVoteSubtitle =>
      'Se passi di qui, aiuta la community a tenere la mappa aggiornata.';

  @override
  String get detailVoteThanksPresent =>
      'Grazie! Hai confermato che è ancora lì.';

  @override
  String get detailVoteThanksGone =>
      'Grazie! Se lo confermano altre persone, sparisce dalla mappa.';

  @override
  String get detailVotePresent => 'Sì, è ancora lì';

  @override
  String get detailVoteGone => 'Non c\'è più';

  @override
  String get detailEventTitle => 'Evento di pulizia';

  @override
  String detailEventWhen(String day, String time, String name) {
    return '$day alle $time · organizza $name';
  }

  @override
  String get detailNoParticipants =>
      'Ancora nessun partecipante: sii il primo!';

  @override
  String get detailOnlyYou => 'Partecipi solo tu';

  @override
  String detailYouAndOthers(int count) {
    return 'Tu e altri $count';
  }

  @override
  String detailParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$_temp0';
  }

  @override
  String get detailSeeAll => 'Vedi tutti';

  @override
  String detailParticipantsTitle(int count) {
    return 'Partecipanti ($count)';
  }

  @override
  String detailYouName(String name) {
    return 'Tu, $name';
  }

  @override
  String get detailOrganizerSemantics => 'organizza';

  @override
  String get detailOrganizer => 'Organizza';

  @override
  String detailVoteConfirmedMsg(int points) {
    return 'Grazie! Hai confermato la segnalazione (+$points punto).';
  }

  @override
  String detailVoteUpdatedMsg(int points) {
    return 'Grazie per l\'aggiornamento (+$points punto).';
  }

  @override
  String get detailCleanupTakenMsg => 'Pulizia presa in carico.';

  @override
  String get detailJoinedMsg => 'Partecipazione confermata.';

  @override
  String get detailEventCreatedMsg => 'Evento creato.';

  @override
  String get detailMarkedCleanedMsg => 'Report segnato come ripulito.';

  @override
  String detailQuotaExceeded(int max) {
    return 'Hai raggiunto il limite di $max segnalazioni per oggi. Grazie per l\'impegno: riprova domani!';
  }

  @override
  String get detailMyReportsTitle => 'Le mie segnalazioni';

  @override
  String get detailMyReportsSignIn => 'Accedi per vedere le tue segnalazioni.';

  @override
  String get detailMyReportsErrorTitle => 'Segnalazioni non disponibili';

  @override
  String get detailMyReportsErrorMessage =>
      'Controlla la connessione e riprova.';

  @override
  String get detailMyReportsEmptyTitle =>
      'Non hai ancora inviato segnalazioni.';

  @override
  String get detailMyReportsEmptyMessage =>
      'Hai visto dei rifiuti in giro? Una foto e la posizione: bastano 10 secondi.';

  @override
  String get detailMyReportsEmptyNoteLead => 'La prima vale 1 punto';

  @override
  String get detailMyReportsEmptyNoteText => 'e ti fa entrare in classifica';

  @override
  String get detailMyReportsEmptyAction => 'Fai la prima segnalazione';

  @override
  String get detailNotifUpdateFailed => 'Impossibile aggiornare la notifica.';

  @override
  String get detailNotifTitle => 'Notifiche';

  @override
  String get detailNotifSignInTitle => 'Accedi per vedere le notifiche';

  @override
  String get detailNotifSignInMessage =>
      'Qui trovi gli aggiornamenti sulle tue segnalazioni e sugli eventi a cui partecipi.';

  @override
  String get detailNotifErrorTitle => 'Impossibile caricare le notifiche';

  @override
  String get detailNotifErrorMessage =>
      'Controlla la connessione e riapri la pagina.';

  @override
  String get detailNotifUnread => 'Non letta';

  @override
  String get detailNotifEmptyTitle => 'Nessuna notifica';

  @override
  String get detailNotifEmptyMessage =>
      'Qui arrivano gli aggiornamenti: quando una tua segnalazione viene ripulita, il promemoria degli eventi e i nuovi rifiuti vicino a te.';

  @override
  String get detailNotifUntitled => 'Senza titolo';

  @override
  String get detailTimeNow => 'ora';

  @override
  String detailTimeMinutesAgo(int minutes) {
    return '$minutes min fa';
  }

  @override
  String detailTimeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ore fa',
      one: '1 ora fa',
    );
    return '$_temp0';
  }

  @override
  String get detailTimeYesterday => 'ieri';

  @override
  String detailTimeDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String detailTimeDate(String day, String month, String year) {
    return '$day/$month/$year';
  }

  @override
  String get detailWeekdaysShort => 'lun,mar,mer,gio,ven,sab,dom';

  @override
  String get detailMonthsShort =>
      'gen,feb,mar,apr,mag,giu,lug,ago,set,ott,nov,dic';

  @override
  String get mapNavMap => 'Mappa';

  @override
  String get mapNavLeaderboard => 'Classifica';

  @override
  String get mapNavProfile => 'Profilo';

  @override
  String get mapNavReport => 'Segnala';

  @override
  String get mapNavReportSemantics => 'Segnala un trashpot, più 1 punto';

  @override
  String mapHeaderBadge(String label) {
    return '$label, ci sono novità';
  }

  @override
  String get mapHeaderNotifications => 'Notifiche';

  @override
  String mapHeaderPoints(int points) {
    return 'I tuoi punti: $points';
  }

  @override
  String get mapGroupToClean => 'Da pulire';

  @override
  String get mapGroupInProgress => 'In corso';

  @override
  String get mapGroupEvent => 'Evento';

  @override
  String get mapGroupCleaned => 'Pulite';

  @override
  String get mapStatusOpen => 'Aperta';

  @override
  String get mapStatusWorking => 'In lavorazione';

  @override
  String get mapStatusClean => 'Pulita';

  @override
  String get mapStatusReported => 'Segnalata';

  @override
  String get mapStatusEventCreated => 'Evento creato';

  @override
  String get mapStatusCleaning => 'Pulizia in corso';

  @override
  String get mapStatusCleanedUp => 'Ripulita';

  @override
  String get mapStatusGone => 'Sparita';

  @override
  String get mapSizeSmall => 'Un sacchetto';

  @override
  String get mapSizeSmallPeople => '1 persona';

  @override
  String get mapSizeMedium => 'Qualche sacco';

  @override
  String get mapSizeMediumPeople => '2–3 persone';

  @override
  String get mapSizeLarge => 'Molti sacchi';

  @override
  String get mapSizeLargePeople => '+3 persone';

  @override
  String get mapPlaceBeach => 'Spiaggia';

  @override
  String get mapPlacePark => 'Parco';

  @override
  String get mapPlaceRoadside => 'Bordo strada';

  @override
  String get mapPlaceParking => 'Parcheggio';

  @override
  String get mapPlaceRiver => 'Lungo fiume';

  @override
  String get mapWasteAbandoned => 'Rifiuti abbandonati';

  @override
  String get mapWasteDump => 'Discarica abusiva';

  @override
  String get mapWasteHazardous => 'Rifiuti pericolosi';

  @override
  String get mapWasteGeneric => 'Rifiuti';

  @override
  String get mapAddressFallback => 'Posizione rilevata dal dispositivo';

  @override
  String get mapCardPending => 'In approvazione';

  @override
  String get mapCardToClean => 'Da pulire';

  @override
  String get mapCardTaken => 'Presa in carico';

  @override
  String get mapCardCleaning => 'Pulizia in corso';

  @override
  String get mapCardEvent => 'Evento';

  @override
  String mapCardEventOn(String day) {
    return 'Evento $day';
  }

  @override
  String get mapCardCleaned => 'Pulita';

  @override
  String get mapCardGone => 'Sparita';

  @override
  String mapCardDistance(String distance) {
    return 'a $distance';
  }

  @override
  String mapGpsUnavailableError(String error) {
    return 'GPS non disponibile: $error';
  }

  @override
  String get mapNoMapsTitle =>
      'Google Maps è disponibile su Android, iOS e web.';

  @override
  String get mapNoMapsMessage =>
      'Esegui l\'app su emulatore/dispositivo o Chrome per vedere la mappa.';

  @override
  String get mapReportsUnavailable => 'Segnalazioni non disponibili';

  @override
  String get mapCheckConnection => 'Controlla la connessione e riprova.';

  @override
  String mapReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segnalazioni',
      one: '1 segnalazione',
    );
    return '$_temp0';
  }

  @override
  String mapSubtitleRecent(String countLabel) {
    return '$countLabel recenti · posizione non disponibile';
  }

  @override
  String mapSubtitleWithin(String countLabel, int km) {
    return '$countLabel entro $km km';
  }

  @override
  String get mapEmptyFiltered => 'Nessuna segnalazione con questi filtri.';

  @override
  String mapEmptyRadius(int km) {
    return 'Nessuna segnalazione entro $km km.\nProva ad allargare il raggio.';
  }

  @override
  String mapEmptyRadiusFiltered(int km) {
    return 'Nessuna segnalazione entro $km km con questi filtri.\nProva ad allargare il raggio o a scegliere altri stati.';
  }

  @override
  String get mapSatelliteView => 'Vista satellite';

  @override
  String get mapMapView => 'Vista mappa';

  @override
  String get mapCenterOnMe => 'Centra sulla mia posizione';

  @override
  String get mapRecentReports => 'Segnalazioni recenti';

  @override
  String get mapNearYou => 'Vicino a te';

  @override
  String get mapAllReports => 'Tutte le segnalazioni';

  @override
  String get mapSeeAll => 'Vedi tutte';

  @override
  String get mapEmptyTitle => 'Niente da queste parti';

  @override
  String mapNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punti da pulire qui vicino.',
      one: '1 punto da pulire qui vicino.',
    );
    return '$_temp0';
  }

  @override
  String mapNudgeSemantics(int points, int total) {
    return 'Ogni pulizia vale $points punti, in tutto $total.';
  }

  @override
  String mapNudgeWorth(int points) {
    return 'Ogni pulizia vale $points punti.';
  }

  @override
  String get mapFilterAllStatuses => 'Tutti gli stati';

  @override
  String mapFilterStatusCount(int count) {
    return '$count stati';
  }

  @override
  String get mapRadiusTooltip => 'Raggio di ricerca';

  @override
  String mapRadiusWithin(int km) {
    return 'Entro $km km';
  }

  @override
  String mapRadiusKm(int km) {
    return '$km km';
  }

  @override
  String get mapRadius => 'Raggio';

  @override
  String get mapFilterShowAll => 'Mostra tutti';

  @override
  String mapFilterSemantics(String label) {
    return 'Filtra per stato: $label';
  }

  @override
  String get mapReportTitle => 'Segnala';

  @override
  String mapReadyCount(int ready) {
    return '$ready di 3 pronti';
  }

  @override
  String get mapStepPhoto => 'Foto';

  @override
  String get mapStepPosition => 'Posizione';

  @override
  String get mapStepSize => 'Quantità';

  @override
  String get mapStepDone => 'fatto';

  @override
  String get mapStepTodo => 'da fare';

  @override
  String get mapHowMuch => 'Quanto ce n\'è?';

  @override
  String get mapWhatTrash => 'Che rifiuti hai trovato?';

  @override
  String get mapWhereIsIt => 'Dove si trova?';

  @override
  String get mapParkingNearby => 'Parcheggio vicino?';

  @override
  String get mapDescription => 'Descrizione';

  @override
  String get mapDescriptionHint =>
      'Es. sacchi neri a bordo strada, vicino al parcheggio';

  @override
  String get mapExtrasTitle => 'Info aggiuntive';

  @override
  String get mapExtrasEmpty => 'Tipo, luogo, parcheggio, descrizione';

  @override
  String mapExtrasFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compilate su 4',
      one: '1 compilata su 4',
    );
    return '$_temp0';
  }

  @override
  String get mapDuplicateTitle => 'Forse è già stato segnalato';

  @override
  String mapDuplicateBody(int meters) {
    return 'A $meters m da qui c\'è già una segnalazione ancora da pulire:';
  }

  @override
  String mapDuplicateOthers(int count) {
    return '(e altre $count vicine)';
  }

  @override
  String get mapDuplicateHint =>
      'Se è lo stesso rifiuto, aprila invece di crearne una nuova.';

  @override
  String get mapDuplicateSendAnyway => 'È un altro, invia';

  @override
  String get mapDuplicateOpen => 'Apri quella';

  @override
  String get mapPhotoAttached => 'Foto allegata alla segnalazione.';

  @override
  String get mapPhotoPickError => 'Impossibile selezionare la foto.';

  @override
  String get mapGpsAcquired => 'Posizione GPS acquisita.';

  @override
  String get mapLocationError =>
      'Impossibile ottenere la posizione attuale del dispositivo.';

  @override
  String get mapPhotoAttachedLabel => 'Foto allegata';

  @override
  String get mapChangePhoto => 'Cambia foto';

  @override
  String get mapAddPhotoLabel => 'Aggiungi una foto dei rifiuti';

  @override
  String get mapTakeOrChoosePhoto => 'Scatta o scegli una foto';

  @override
  String get mapPhotoPrivacyHint =>
      'Inquadra solo i rifiuti: niente volti né targhe.';

  @override
  String get mapGpsResolving => 'Recupero posizione…';

  @override
  String get mapGpsUnavailable => 'Posizione non disponibile';

  @override
  String get mapGpsWait => 'Attendi qualche secondo';

  @override
  String get mapGpsTapToRetry => 'Tocca il mirino per riprovare';

  @override
  String mapGpsAccuracy(int meters) {
    return 'GPS, precisione $meters m';
  }

  @override
  String get mapGpsRefresh => 'Aggiorna posizione';

  @override
  String mapNearbyAlready(int meters) {
    return 'C\'è già una segnalazione a $meters m.';
  }

  @override
  String get mapNearbyPending =>
      'È in attesa di approvazione: se sono gli stessi rifiuti, non serve inviarne un\'altra.';

  @override
  String mapNearbyConfirm(int points) {
    return 'Se sono gli stessi rifiuti, confermala: vale comunque $points punto.';
  }

  @override
  String get mapViewReport => 'Vedi segnalazione';

  @override
  String get mapSending => 'Invio in corso…';

  @override
  String get mapSendReport => 'Invia segnalazione';

  @override
  String mapPointsBadge(int points) {
    return '+$points pt';
  }

  @override
  String get mapTakePhoto => 'Scatta foto';

  @override
  String get mapChooseFromGallery => 'Scegli dalla galleria';

  @override
  String get mapSubmitted =>
      'Segnalazione inviata! Sarà visibile a tutti dopo un breve controllo.';

  @override
  String get mapSubmitFailed => 'Invio segnalazione non riuscito.';

  @override
  String get mapBackendUnavailable =>
      'Backend non disponibile: verifica Firebase e riprova.';

  @override
  String get mapErrorPhotoMissing => 'Aggiungi una foto dei rifiuti.';

  @override
  String get mapErrorLocationMissing =>
      'Posizione non disponibile: attiva il GPS e riprova.';

  @override
  String get mapErrorSizeMissing => 'Indica quanti rifiuti ci sono.';

  @override
  String get mapErrorInvalidPhoto =>
      'Foto non valida o danneggiata. Scegline un\'altra.';

  @override
  String get mapErrorLocationServicesOff =>
      'Servizi di localizzazione disattivati sul dispositivo.';

  @override
  String get mapErrorLocationDenied => 'Permesso posizione negato.';

  @override
  String get mapGateOffBadge => 'Posizione disattivata';

  @override
  String get mapGateOffTitle => 'Attiva la posizione';

  @override
  String get mapGateOffMessage =>
      'Ci serve per mostrarti i rifiuti vicino a te e per registrare dove si trovano quelli che segnali.';

  @override
  String get mapGateOpenSettings => 'Apri le impostazioni';

  @override
  String get mapGateDeniedBadge => 'Permesso mancante';

  @override
  String get mapGateDeniedTitle => 'Consenti la posizione';

  @override
  String get mapGateDeniedMessage =>
      'Per segnalare rifiuti e vedere quelli vicino a te, Trashpotting ha bisogno del permesso di accedere alla tua posizione.';

  @override
  String get mapGateDeniedAction => 'Consenti accesso';

  @override
  String get mapGateForeverBadge => 'Permesso negato';

  @override
  String get mapGateForeverTitle => 'Riattiva il permesso';

  @override
  String get mapGateForeverMessage =>
      'Nelle impostazioni dell\'app vai su Autorizzazioni → Posizione e scegli \"Consenti solo mentre usi l\'app\".';

  @override
  String get mapGatePrivacyNote =>
      'La usiamo solo mentre usi l\'app. Gli altri non vedono mai dove sei.';

  @override
  String get mapGateSignOut => 'Esci dall\'account';

  @override
  String get mapSubmittedBadge => 'In attesa di approvazione';

  @override
  String get mapSubmittedTitle => 'Segnalazione inviata!';

  @override
  String get mapSubmittedBody =>
      'La controlliamo al più presto. Quando viene approvata compare sulla mappa per tutti e chi abita vicino riceve un avviso. Nel frattempo la vedi solo tu, con la clessidra.';

  @override
  String get mapSubmittedNoteLead => 'Grazie!';

  @override
  String mapSubmittedNoteText(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti',
      one: '1 punto',
    );
    return 'All\'approvazione ricevi $_temp0 in classifica.';
  }

  @override
  String get mapBackToMap => 'Torna alla mappa';

  @override
  String get mapReportAnother => 'Segnala un altro trashpot';

  @override
  String get profileLogoutDone => 'Logout effettuato.';

  @override
  String get profileLogoutFailed => 'Logout non riuscito.';

  @override
  String get profilePhotoUpdated => 'Foto profilo aggiornata.';

  @override
  String get profilePhotoNotUpdated => 'Foto non aggiornata.';

  @override
  String get profileUser => 'Utente';

  @override
  String get profileGuest => 'Ospite';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get profileSettings => 'Impostazioni';

  @override
  String get profileEmailVerified => 'Email verificata';

  @override
  String get profileAdminBadge => 'Admin';

  @override
  String get profileSignInHint =>
      'Accedi per salvare segnalazioni e notifiche.';

  @override
  String get profileFirebaseOff => 'Firebase non attivo: vedi strumenti debug.';

  @override
  String get profileMyReports => 'Le mie segnalazioni';

  @override
  String get profileAdmin => 'Amministrazione';

  @override
  String get profileInstallApp => 'Installa l\'app';

  @override
  String get profileInstallAppSubtitle => 'Sulla schermata Home del telefono';

  @override
  String get profileHelp => 'Aiuto e feedback';

  @override
  String get profileLogout => 'Logout';

  @override
  String get profileChangePhoto => 'Cambia foto profilo';

  @override
  String get profileFirstStepsTitle => 'Inizia a fare la differenza';

  @override
  String get profileFirstStepsSubtitle =>
      'Completa i primi passi e scala la classifica.';

  @override
  String get profileStepVerifyEmail => 'Verifica la tua email';

  @override
  String get profileStepAccountActive => 'Account attivo';

  @override
  String get profileStepOpenLink => 'Apri il link che ti abbiamo inviato';

  @override
  String get profileStepFirstReport => 'Fai la prima segnalazione';

  @override
  String get profileStepFirstReportSubtitle =>
      'Una foto e la posizione, 10 secondi';

  @override
  String get profileStepFirstCleanup => 'Completa la prima pulizia';

  @override
  String get profileStepFirstCleanupSubtitle =>
      'Prendila in carico dalla mappa';

  @override
  String get profileReportNow => 'Segnala ora';

  @override
  String profileStepDoneSemantics(String title) {
    return '$title: fatto';
  }

  @override
  String profileStepTodoSemantics(String title) {
    return '$title: da fare';
  }

  @override
  String get profileStepDone => 'Fatto';

  @override
  String profilePointsBadge(int points) {
    return '+$points pt';
  }

  @override
  String get profileContribution => 'Il tuo contributo';

  @override
  String profileStatReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'segnalazioni',
      one: 'segnalazione',
    );
    return '$_temp0';
  }

  @override
  String profileStatCleanups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pulizie',
      one: 'pulizia',
    );
    return '$_temp0';
  }

  @override
  String get profileStatPoints => 'punti';

  @override
  String get profileStatsUnavailable => 'Statistiche non disponibili';

  @override
  String get profileLbYou => 'Tu';

  @override
  String get profileLbYouLower => 'tu';

  @override
  String profileLbYouName(String name) {
    return 'Tu, $name';
  }

  @override
  String get profileLbUnavailable => 'Classifica non disponibile';

  @override
  String get profileLbUnavailableLater =>
      'Classifica non disponibile. Riprova più tardi.';

  @override
  String get profileCheckConnection => 'Controlla la connessione e riprova.';

  @override
  String get profileLbBeFirst => 'Sii il primo a segnalare!';

  @override
  String get profileLbPodiumOpen => 'C\'è ancora posto sul podio!';

  @override
  String get profileLbPodiumFull => 'Il podio è al completo!';

  @override
  String get profileLbUpdatesEachReport =>
      'La classifica si aggiorna a ogni segnalazione.';

  @override
  String get profileLbJoinHint =>
      'Segnala o pulisci una zona per entrare in classifica.';

  @override
  String get profileLbNoOthers =>
      'Non ci sono ancora altri utenti in classifica.';

  @override
  String get profileLbLeading => 'Sei in testa, continua così!';

  @override
  String get profileLbFirstReportHint =>
      'Fai la prima segnalazione per entrare in classifica';

  @override
  String get profileLbKeepGoing => 'Continua così!';

  @override
  String profileLbClimbOneReport(String name) {
    return '1 segnalazione e superi $name';
  }

  @override
  String profileLbClimbOneCleanup(String name) {
    return '1 pulizia e superi $name';
  }

  @override
  String profileLbClimbPoints(int missing, String name) {
    return '$missing punti e superi $name';
  }

  @override
  String get profileLbTitle => 'Classifica';

  @override
  String get profileLbSubtitle => 'Chi ha fatto di più per il territorio';

  @override
  String profileLbRankSemantics(int rank, String name, int points) {
    return '$rank° posto, $name, $points punti';
  }

  @override
  String profileLbReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segnalazioni',
      one: '1 segnalazione',
    );
    return '$_temp0';
  }

  @override
  String get profileLbPointsUnit => 'punti';

  @override
  String profileLbRankShort(int rank) {
    return '$rank°';
  }

  @override
  String get profileLbPtUnit => ' pt';

  @override
  String profileLbMyPosition(int rank, int points, String hint) {
    return 'La tua posizione: $rank°, $points punti. $hint';
  }

  @override
  String get profileSettingsNotifications => 'Notifiche';

  @override
  String get profileSettingsNearby => 'Segnalazioni vicino a me';

  @override
  String get profileSettingsNearbySubtitle =>
      'Al massimo una al giorno, entro 5 km dall\'ultima posizione in cui hai aperto l\'app.';

  @override
  String get profileSettingsNotificationsNote =>
      'Ricevi sempre le notifiche quando una tua segnalazione viene ripulita e il giorno prima degli eventi a cui partecipi. Puoi disattivare tutte le notifiche dalle impostazioni di Android.';

  @override
  String get profileThemeSection => 'Aspetto';

  @override
  String get profileThemeLight => 'Chiaro';

  @override
  String get profileThemeDark => 'Scuro';

  @override
  String get profileThemeSystem => 'Automatico (di sistema)';

  @override
  String get profileAccountDeleted => 'Account eliminato.';

  @override
  String get profileAccountDeleteFailed => 'Eliminazione account non riuscita.';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileDeleteAccount => 'Elimina account';

  @override
  String get profileDeleteAccountSubtitle =>
      'Elimina definitivamente il tuo account';

  @override
  String get profileDeleteAccountBody =>
      'Questa azione è irreversibile.\n\nIl tuo account e il tuo posto in classifica verranno eliminati. Le tue segnalazioni rimarranno sulla mappa in forma anonima.\n\nInserisci la password per confermare.';

  @override
  String get profilePassword => 'Password';

  @override
  String get profileShowPassword => 'Mostra password';

  @override
  String get profileHidePassword => 'Nascondi password';

  @override
  String get profileFaqVerifyQ =>
      'Perché la mia segnalazione non compare subito sulla mappa?';

  @override
  String get profileFaqVerifyA =>
      'Ogni nuova segnalazione viene controllata prima di essere pubblicata. Finché è in approvazione la vedi solo tu, con la clessidra; quando viene approvata ricevi il punto e chi abita vicino riceve un avviso.';

  @override
  String get profileFaqStatesQ =>
      'Cosa significano gli stati di una segnalazione?';

  @override
  String get profileFaqStatesA =>
      '\"In approvazione\": appena inviata. \"Da pulire\": pubblicata sulla mappa. \"In corso\": qualcuno se ne sta occupando o c\'è un evento in programma. \"Ripulita\": rimossa, con la foto finale. Se più persone indicano che non c\'è più, sparisce dalla mappa.';

  @override
  String get profileFaqPointsQ => 'Come guadagno punti in classifica?';

  @override
  String get profileFaqPointsA =>
      'Segnalazione approvata: 1 punto. Pulizia completata (con la foto finale): 2 punti. Rispondere a \"È ancora lì?\" su una segnalazione vicina: 1 punto.';

  @override
  String get profileFaqPhotosQ => 'Chi vede le mie foto?';

  @override
  String get profileFaqPhotosA =>
      'Finché la segnalazione è in approvazione, la foto è privata. Dopo l\'approvazione è visibile a chi usa l\'app. Inquadra solo i rifiuti: le foto con volti o targhe riconoscibili non vengono approvate.';

  @override
  String get profileFaqLocationQ => 'Perché serve la posizione?';

  @override
  String get profileFaqLocationA =>
      'Per mettere la segnalazione nel punto giusto e mostrarti quelle vicino a te. Trovi i dettagli nell\'informativa privacy, qui sotto.';

  @override
  String get profileFaqCostQ => 'Quanto costa?';

  @override
  String get profileFaqCostA =>
      'Niente: Trashpotting è gratuita e senza pubblicità.';

  @override
  String get profileFaqDeleteQ => 'Posso eliminare una mia segnalazione?';

  @override
  String get profileFaqDeleteA =>
      'Non direttamente dall\'app: se c\'è un errore, scrivici. Se elimini il tuo account (Profilo → Impostazioni → Elimina account), le tue segnalazioni restano sulla mappa in forma anonima.';

  @override
  String get profileFeedbackSubject => 'Feedback Trashpotting';

  @override
  String profileFeedbackBody(String version, String uid) {
    return '\n\n---\nVersione app: $version\nID utente: $uid';
  }

  @override
  String profileNoMailApp(String email) {
    return 'Nessuna app di posta trovata. Scrivici a $email';
  }

  @override
  String get profileFaqSection => 'Domande frequenti';

  @override
  String get profileContactsSection => 'Contatti e documenti';

  @override
  String get profileWriteToUs => 'Scrivici';

  @override
  String get profileWriteToUsSubtitle => 'Dubbi, problemi o idee';

  @override
  String get profilePrivacyPolicy => 'Informativa privacy';

  @override
  String get profileTerms => 'Termini d\'uso';

  @override
  String get adminTitle => 'Amministrazione';

  @override
  String get adminNewReports => 'Nuove segnalazioni';

  @override
  String get adminToApprove => 'Da approvare';

  @override
  String get adminToApproveSubtitle => 'Foto e dettagli da controllare';

  @override
  String adminPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in attesa',
      one: '1 in attesa',
      zero: 'Nessuna in attesa',
    );
    return '$_temp0';
  }

  @override
  String get adminLists => 'Elenchi';

  @override
  String get adminAllTrashpots => 'Tutti i trashpot';

  @override
  String get adminAllTrashpotsSubtitle =>
      'Dal più recente, con filtri per stato';

  @override
  String get adminUsers => 'Utenti';

  @override
  String get adminUsersSubtitle => 'Email, punti, segnalazioni, blocco';

  @override
  String get adminModeration => 'Moderazione';

  @override
  String get adminModerationTile => 'Contenuti e utenti bloccati';

  @override
  String get adminModerationTileSubtitle =>
      'Segnalati dagli utenti, spariti, bloccati';

  @override
  String get adminPushOn => 'Notifiche attive su questo dispositivo.';

  @override
  String get adminPushBlocked =>
      'Il browser ha bloccato le notifiche: riattivale dalle impostazioni del sito.';

  @override
  String get adminPushUnavailable =>
      'Notifiche non disponibili qui. Su iPhone aggiungi prima l\'app alla schermata Home.';

  @override
  String get adminPushTile => 'Avvisi su questo dispositivo';

  @override
  String get adminPushChecking => 'Controllo in corso…';

  @override
  String get adminPushTileOn =>
      'Attivi: ti avvisiamo a ogni nuova segnalazione';

  @override
  String get adminPushTileBlocked =>
      'Bloccati dal browser: riattivali dal sito';

  @override
  String get adminPushTileOff =>
      'Tocca per ricevere un avviso a ogni segnalazione';

  @override
  String get adminPushTileUnsupported => 'Non disponibili in questo browser';

  @override
  String get adminQueueUnavailable => 'Coda non disponibile';

  @override
  String get adminNothingToApprove => 'Niente da approvare';

  @override
  String get adminNothingToApproveMessage =>
      'Le nuove segnalazioni compaiono qui.';

  @override
  String get adminDeletedAccount => 'account eliminato';

  @override
  String adminAuthor(String name) {
    return 'Autore: $name';
  }

  @override
  String get adminReject => 'Rifiuta';

  @override
  String get adminApprove => 'Approva';

  @override
  String get adminNoUsers => 'Nessun utente';

  @override
  String get adminNoUsersMessage => 'Gli iscritti compaiono qui.';

  @override
  String adminUserUnblocked(String name) {
    return '$name sbloccato.';
  }

  @override
  String adminUserJoined(String date) {
    return 'Iscritto il $date';
  }

  @override
  String adminUserLastSignIn(String date) {
    return 'ultimo accesso $date';
  }

  @override
  String profilePointsShort(int points) {
    return '$points pt';
  }

  @override
  String get adminEmailToVerify => 'Email da verificare';

  @override
  String get adminBlocked => 'Bloccato';

  @override
  String get adminUnblock => 'Sblocca';

  @override
  String get adminBlock => 'Blocca';

  @override
  String get adminFilterAll => 'Tutte';

  @override
  String get adminFilterPending => 'In approvazione';

  @override
  String get adminFilterToClean => 'Da pulire';

  @override
  String get adminFilterInProgress => 'In corso';

  @override
  String get adminFilterEvent => 'Evento';

  @override
  String get adminFilterCleaned => 'Pulite';

  @override
  String get adminFilterGone => 'Sparite';

  @override
  String get adminNoReports => 'Nessuna segnalazione';

  @override
  String get adminNoReportsForFilter => 'Con questo filtro non c\'è niente.';

  @override
  String get adminTabFlagged => 'Segnalati';

  @override
  String get adminTabGone => 'Sparite';

  @override
  String get adminTabBlocked => 'Bloccati';

  @override
  String get adminLoadReportsError => 'Impossibile caricare le segnalazioni.';

  @override
  String get adminNoFlags => 'Nessun contenuto da controllare.';

  @override
  String get adminReportAlreadyRemoved => 'Segnalazione già rimossa';

  @override
  String get adminOpen => 'Apri';

  @override
  String get adminFlagsArchived => 'Segnalazioni archiviate.';

  @override
  String get adminArchive => 'Archivia';

  @override
  String get adminIgnore => 'Ignora';

  @override
  String get adminRemove => 'Rimuovi';

  @override
  String get adminBlockAuthor => 'Blocca autore';

  @override
  String get adminNoGone => 'Nessuna segnalazione sparita.';

  @override
  String adminGoneVotes(int gone, int confirmations) {
    return '$gone \"non c\'è più\" · $confirmations conferme';
  }

  @override
  String get adminReportRestored => 'Segnalazione rimessa sulla mappa.';

  @override
  String get adminRestore => 'Ripristina';

  @override
  String get adminLoadBlockedError =>
      'Impossibile caricare gli utenti bloccati.';

  @override
  String get adminNoBlocked => 'Nessun utente bloccato.';

  @override
  String adminBlockedOn(String date) {
    return 'Bloccato il $date';
  }

  @override
  String get adminFlagReasonInappropriate => 'Foto o testo inappropriati';

  @override
  String get adminFlagReasonSpam => 'Spam o segnalazione falsa';

  @override
  String get adminReasonRecognizable => 'Persone o targhe riconoscibili';

  @override
  String get adminFlagReasonPersonalData => 'Altri dati personali visibili';

  @override
  String get adminFlagReasonOther => 'Altro';

  @override
  String get adminRemoveReportTitle => 'Rimuovere la segnalazione?';

  @override
  String get adminRemoveReportMessage =>
      'Sparirà dalla mappa per tutti e le sue foto verranno eliminate. Una copia resta nell\'archivio di moderazione.';

  @override
  String get adminReportRemoved => 'Segnalazione rimossa.';

  @override
  String get adminCantBlockSelf => 'Non puoi bloccare il tuo account.';

  @override
  String get adminBlockAuthorTitle => 'Bloccare l\'autore?';

  @override
  String get adminBlockAuthorMessage =>
      'Non potrà più pubblicare segnalazioni, partecipare alle pulizie né guadagnare punti. Puoi sbloccarlo in qualsiasi momento da Amministrazione → Moderazione → Bloccati.';

  @override
  String get adminUserBlocked => 'Utente bloccato.';

  @override
  String get adminAlreadyFlagged =>
      'Hai già segnalato questo contenuto. Grazie!';

  @override
  String get adminFlagSent => 'Grazie, un moderatore controllerà il contenuto.';

  @override
  String get adminFlagTitle => 'Segnala contenuto';

  @override
  String get adminFlagDetails => 'Dettagli (facoltativo)';

  @override
  String get adminSend => 'Invia';

  @override
  String get adminRejectReasonNoTrash => 'La foto non mostra rifiuti';

  @override
  String get adminRejectReasonUnsuitable => 'Foto inadatta';

  @override
  String get adminRejectReasonDuplicate => 'Segnalazione doppia';

  @override
  String get adminReportApproved =>
      'Segnalazione approvata: ora la vedono tutti.';

  @override
  String get adminReportRejected => 'Segnalazione rifiutata.';

  @override
  String get adminRejectTitle => 'Rifiutare la segnalazione?';

  @override
  String get adminRejectMessage =>
      'Verrà eliminata con la foto. L\'autore riceverà una notifica con il motivo.';

  @override
  String get profileOperationFailed => 'Operazione non riuscita.';

  @override
  String get profileListUnavailable => 'Elenco non disponibile';

  @override
  String get profileLoadMore => 'Carica altri';

  @override
  String get profileLoadingInProgress => 'Caricamento in corso';

  @override
  String profileButtonBusy(String label) {
    return '$label, in corso';
  }

  @override
  String get profileSuperadminBadge => 'Superadmin';

  @override
  String get adminUsersSubtitleAdmin => 'Punti, segnalazioni, blocco';

  @override
  String get adminUsersSubtitleSuper =>
      'Email, punti, segnalazioni, blocco, ruoli';

  @override
  String get adminMakeAdmin => 'Rendi admin';

  @override
  String get adminRevokeAdmin => 'Revoca admin';

  @override
  String adminMakeAdminTitle(String name) {
    return 'Rendere admin $name?';
  }

  @override
  String get adminMakeAdminMessage =>
      'Potrà approvare e rifiutare le segnalazioni, eliminare e ripristinare trashpot e bloccare gli utenti. Non vedrà le email degli utenti e non potrà gestire gli altri admin.';

  @override
  String adminRevokeAdminTitle(String name) {
    return 'Revocare il ruolo di admin a $name?';
  }

  @override
  String get adminRevokeAdminMessage =>
      'Perderà subito i poteri di admin. Le azioni già fatte restano nel registro.';

  @override
  String adminRoleGranted(String name) {
    return '$name ora è admin.';
  }

  @override
  String adminRoleRevoked(String name) {
    return '$name non è più admin.';
  }

  @override
  String get adminSuperadminTag => 'Superadmin';

  @override
  String get adminLog => 'Registro azioni';

  @override
  String get adminLogSubtitle => 'Cosa hanno fatto gli admin';

  @override
  String get adminLogEmpty => 'Nessuna azione';

  @override
  String get adminLogEmptyMessage =>
      'Qui compariranno approvazioni, rimozioni, blocchi e nomine degli admin.';

  @override
  String get adminLogSomeone => 'Un admin';

  @override
  String get adminLogApprove => 'ha approvato';

  @override
  String get adminLogReject => 'ha rifiutato';

  @override
  String get adminLogRemove => 'ha eliminato';

  @override
  String get adminLogRestore => 'ha ripristinato';

  @override
  String get adminLogBlock => 'ha bloccato';

  @override
  String get adminLogUnblock => 'ha sbloccato';

  @override
  String get adminLogGrantAdmin => 'ha nominato admin';

  @override
  String get adminLogRevokeAdmin => 'ha revocato il ruolo di admin a';

  @override
  String get adminLogUnknown => 'ha fatto un\'azione su';

  @override
  String adminLogReason(String reason) {
    return 'Motivo: $reason';
  }
}
