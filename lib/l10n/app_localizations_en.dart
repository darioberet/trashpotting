// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authIntro1Title => 'Spotted some trash?\nReport it in 10 seconds';

  @override
  String get authIntro1Body =>
      'A photo, your location and you\'re done: the report shows up on the map for everyone.';

  @override
  String get authIntro2Title => 'Let\'s clean up together';

  @override
  String get authIntro2Body =>
      'Take care of a spot yourself or organize a cleanup with people near you.';

  @override
  String get authIntro3Title => 'Every action counts\n(and earns points)';

  @override
  String get authIntro3Body =>
      '1 point for every report, 2 for every completed cleanup. Climb your local leaderboard!';

  @override
  String get authOnboardingSaveError => 'Couldn\'t complete your profile.';

  @override
  String get authSkip => 'Skip';

  @override
  String get authSkipForNow => 'Skip for now';

  @override
  String get authLocationTitle => 'We need your location';

  @override
  String get authLocationBody =>
      'To show you trash near you and record where the piles you report are. We only use it while you\'re using the app, and other users can\'t see where you are.';

  @override
  String get authModeSelf => 'I\'ll handle it';

  @override
  String get authModeGroupEvent => 'Group event';

  @override
  String get authPointsReport => 'report';

  @override
  String get authPointsCleanup => 'cleanup';

  @override
  String get authPointsShort => 'pts';

  @override
  String get authChangePhoto => 'Change profile photo';

  @override
  String get authAddPhoto => 'Add profile photo';

  @override
  String get authProfileTitle => 'What should we call you?';

  @override
  String get authProfileBody =>
      'Pick a username and, if you like, a photo. That\'s what others will see on the leaderboard. You can change them anytime.';

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authUsernameHint => 'E.g. Charlie';

  @override
  String get authOnLeaderboard => 'On the leaderboard';

  @override
  String get authUserFallback => 'User';

  @override
  String authPageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get authAllowLocation => 'Allow location';

  @override
  String get authStart => 'Get started';

  @override
  String get authNext => 'Next';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetBody =>
      'Enter your email. We\'ll send you a link to reset your password.';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String authResetSent(String email) {
    return 'Reset email sent to $email.';
  }

  @override
  String get authResetFailed => 'Couldn\'t send the reset email.';

  @override
  String get authSend => 'Send';

  @override
  String get authBackendUnavailable =>
      'Backend unavailable: check Firebase and try again.';

  @override
  String get authLoginDone => 'You\'re logged in.';

  @override
  String get authLoginFailed => 'Login failed.';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Log in to keep making a difference';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authFirebaseUnavailable =>
      'Firebase unavailable. Check the configuration.';

  @override
  String get authLogIn => 'Log in';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authAboutLink => 'What is Trashpotting';

  @override
  String get authPrivacyLink => 'Privacy';

  @override
  String get authTermsLink => 'Terms of use';

  @override
  String get authHeroReport => 'Report';

  @override
  String get authHeroClean => 'Clean up';

  @override
  String get authHeroPoints => 'Earn points';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get authRegisterDone => 'You\'re signed up! Check your email.';

  @override
  String get authRegisterFailed => 'Sign-up failed.';

  @override
  String get authBackToLogin => 'Back to login';

  @override
  String get authRegisterHeader => 'Sign up';

  @override
  String get authCreateAccount => 'Create your account';

  @override
  String get authRegisterSubtitle =>
      'After signing up you\'ll need to verify your email.';

  @override
  String get authUsernameOptional => 'Username (optional)';

  @override
  String get authTermsRequired =>
      'To sign up you need to accept the terms and privacy policy';

  @override
  String get authRegistering => 'Signing up…';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authEveryActionCounts => 'Every action counts';

  @override
  String get authPasswordWeak => 'Weak password';

  @override
  String get authPasswordFair => 'Fair password';

  @override
  String get authPasswordGood => 'Good password';

  @override
  String get authPasswordGreat => 'Great password';

  @override
  String get authTermsPrefix =>
      'I\'m at least 14 and I\'ve read and accept the ';

  @override
  String get authTermsAnd => ' and the ';

  @override
  String get authPrivacyPolicyLink => 'Privacy policy';

  @override
  String get authTermsSuffix => '.';

  @override
  String get authEmailNotVerifiedYet => 'Email not verified yet.';

  @override
  String get authVerificationResent => 'Verification email sent again.';

  @override
  String get authVerificationSendFailed =>
      'Couldn\'t send the verification email.';

  @override
  String get authLastStep => 'Last step';

  @override
  String get authVerifyEmailTitle => 'Verify your email';

  @override
  String get authVerifyEmailBody =>
      'We sent you a verification link. Open it to activate your account.';

  @override
  String authVerifyEmailBodyTo(String email) {
    return 'We sent a verification link to $email. Open it to activate your account.';
  }

  @override
  String get authVerifyEmailSpamHint =>
      'Can\'t find it? Check your spam or promotions folder too.';

  @override
  String get authVerifying => 'Checking…';

  @override
  String get authIVerified => 'I\'ve verified my email';

  @override
  String get authSending => 'Sending…';

  @override
  String get authResendEmail => 'Resend email';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authInvalidEmail => 'Invalid email';

  @override
  String get authEnterPassword => 'Enter your password';

  @override
  String get authMin6Chars => 'At least 6 characters';

  @override
  String get authErrGeneric => 'Something went wrong.';

  @override
  String get authErrWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrWrongPassword => 'Wrong password.';

  @override
  String get authErrEmailInUse => 'Email already in use. Try logging in.';

  @override
  String get authErrInvalidEmail => 'Invalid email format.';

  @override
  String get authErrWeakPassword =>
      'Password too weak. Use at least 6 characters.';

  @override
  String get authErrUserDisabled => 'Account disabled. Contact support.';

  @override
  String get authErrOperationNotAllowed =>
      'Sign-in not allowed. Check the Firebase Auth configuration.';

  @override
  String get authErrNetwork =>
      'Network problem. Check your connection and try again.';

  @override
  String get authErrTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authErrAuthGeneric => 'Authentication error. Try again.';

  @override
  String get authErrStorageNotFound =>
      'Photo upload failed: Firebase Storage can\'t find the destination. Check that the bucket exists and is active in the Firebase project.';

  @override
  String get authErrStorageUnauthenticated =>
      'Photo upload not authorized: App Check or Firebase authentication isn\'t set up correctly.';

  @override
  String get authErrStoragePermission =>
      'Not enough permissions to upload the photo. Check the Firebase Storage rules.';

  @override
  String get authErrStorageRetry =>
      'Photo upload interrupted by the network or server. Try again.';

  @override
  String get authErrStorageGeneric => 'Firebase Storage error. Try again.';

  @override
  String get authErrPermissionDenied =>
      'Not enough permissions to complete this action.';

  @override
  String get authErrUnavailable =>
      'Service temporarily unavailable. Try again shortly.';

  @override
  String get authErrFailedPrecondition =>
      'Backend setup incomplete. Check indexes and rules.';

  @override
  String get authErrFirebaseGeneric => 'Firebase error. Try again.';

  @override
  String authErrTimeout(String message) {
    return '$message This took too long: check your connection and GPS and try again.';
  }

  @override
  String get authErrOperationFailed => 'Something went wrong.';

  @override
  String get authBlockedBadge => 'Account suspended';

  @override
  String get authBlockedTitle => 'Your account is suspended';

  @override
  String get authBlockedBody =>
      'A moderator suspended your account for breaking the community rules. You can\'t post reports or join cleanups.';

  @override
  String get authBlockedMistake => 'Think this is a mistake?';

  @override
  String authBlockedContact(String email) {
    return 'Write to us at $email';
  }

  @override
  String get authSignOut => 'Log out';

  @override
  String get authInstallTitle => 'Install Trashpotting';

  @override
  String get authInstallBannerBody =>
      'Open it from your Home screen, like an app.';

  @override
  String get authInstall => 'Install';

  @override
  String get authNotNow => 'Not now';

  @override
  String get authInstallIos1 => 'Tap Share in the browser bar.';

  @override
  String get authInstallIos2 => 'Choose \"Add to Home Screen\".';

  @override
  String get authInstallIos3 =>
      'Tap \"Add\": the icon shows up with your apps.';

  @override
  String get authInstallAndroid1 => 'Open the browser menu (top right).';

  @override
  String get authInstallAndroid2 =>
      'Choose \"Install app\" or \"Add to Home screen\".';

  @override
  String get authInstallAndroid3 =>
      'Confirm: the icon shows up with your apps.';

  @override
  String get authInstallSheetBody =>
      'Three steps and it\'s on your Home screen, like your other apps.';

  @override
  String get authGotIt => 'Got it';

  @override
  String get authPageNotFound => 'Page not found';

  @override
  String get authGoToMap => 'Go to the map';

  @override
  String get authErrTooManyEmails =>
      'We just sent you an email: wait a minute and check your spam folder too.';

  @override
  String get langAuto => 'Automatic (phone language)';

  @override
  String get langItalian => 'Italiano';

  @override
  String get langEnglish => 'English';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonOk => 'OK';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonGenericError => 'Something went wrong. Please try again.';

  @override
  String get commonNetworkError =>
      'No connection. Check your network and try again.';

  @override
  String get detailVoteFailed => 'Vote not saved.';

  @override
  String detailShareText(String status, String title, String address) {
    return 'Trashpotting report — $status\n$title\n$address';
  }

  @override
  String detailShareEvent(String when, String address) {
    return 'Come clean up with me! Group cleanup $when\n$address';
  }

  @override
  String get detailLoginRequired => 'Log in to update this report.';

  @override
  String get detailActionFailed => 'Something went wrong.';

  @override
  String get detailPickFutureTime => 'Pick a future time for the event.';

  @override
  String get detailTakeFinalPhoto => 'Take final photo';

  @override
  String get detailNetworkError => 'Network error. Check your connection.';

  @override
  String get detailUnavailable =>
      'This report isn\'t available or was deleted.';

  @override
  String get detailPendingHidden =>
      'This report is waiting for approval.\nEveryone will see it once it\'s been checked.';

  @override
  String get detailPendingAdminNote =>
      'Waiting for approval. Check the photo: approve it if it\'s fine, otherwise reject it.';

  @override
  String get detailPendingOwnerNote =>
      'Waiting for approval: everyone will see it once an admin has checked it. You\'ll get your point then.';

  @override
  String get detailGoneNote =>
      'Several people on site said this trash is no longer here.';

  @override
  String get detailCleaningOwnNote =>
      'You\'re cleaning up this spot. When you\'re done, take the final photo.';

  @override
  String detailCleaningByNote(String name) {
    return 'Cleanup in progress by $name.';
  }

  @override
  String get detailShare => 'Share';

  @override
  String get detailGoBack => 'Go back';

  @override
  String detailCleanedBy(String name) {
    return 'Cleaned up by $name';
  }

  @override
  String get detailThanksArea => 'Thank you! This spot is clean again.';

  @override
  String detailThanksPlace(String place) {
    return 'Thank you! $place is clean again.';
  }

  @override
  String detailPointsBadge(int points) {
    return '+$points pts';
  }

  @override
  String get detailUnitMinutes => 'min';

  @override
  String detailUnitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours',
      one: 'hour',
    );
    return '$_temp0';
  }

  @override
  String detailUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get detailFromYou => 'from you';

  @override
  String get detailToCleanIt => 'to clean up';

  @override
  String get detailAgo => 'ago';

  @override
  String detailAgoBy(String name) {
    return 'ago, by $name';
  }

  @override
  String detailConfirmations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'confirmations',
      one: 'confirmation',
    );
    return '$_temp0';
  }

  @override
  String get detailParkingNearby => 'Parking nearby';

  @override
  String get detailNoParkingNearby => 'No parking nearby';

  @override
  String get detailCleanupInfoTitle => 'To clean it up';

  @override
  String get detailOpenOnMap => 'Open on map';

  @override
  String get detailCreateEvent => 'Create event';

  @override
  String get detailWantToClean => 'I\'ll clean it';

  @override
  String get detailStartCleanup => 'Start cleanup';

  @override
  String get detailJoinEvent => 'Join the event';

  @override
  String get detailMarkCleaned => 'Mark as cleaned';

  @override
  String get detailReject => 'Reject';

  @override
  String get detailApprove => 'Approve';

  @override
  String get detailFlagContent => 'Report content';

  @override
  String get detailRemoveReport => 'Remove report';

  @override
  String get detailBlockAuthor => 'Block author';

  @override
  String get detailMoreOptions => 'More options';

  @override
  String get detailPhotoBefore => 'Before';

  @override
  String get detailPhotoAfter => 'After';

  @override
  String detailPhotoSemantics(String label) {
    return '$label photo';
  }

  @override
  String get detailImageUnavailable => 'Image not available';

  @override
  String detailTodayAt(String time) {
    return 'today, $time';
  }

  @override
  String detailYesterdayAt(String time) {
    return 'yesterday, $time';
  }

  @override
  String get detailStepToClean => 'To clean';

  @override
  String get detailStepReported => 'Reported';

  @override
  String get detailStepEvent => 'Event';

  @override
  String get detailStepInProgress => 'In progress';

  @override
  String get detailStepCleaned => 'Cleaned';

  @override
  String detailStatusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String get detailVoteWaitGps =>
      'Waiting for your GPS location before you can answer.';

  @override
  String detailVoteTooFar(int radius, String distance) {
    return 'Get closer to answer: you need to be within $radius m (you\'re $distance away).';
  }

  @override
  String get detailVoteTitle => 'Is it still there?';

  @override
  String get detailVoteSubtitle =>
      'If you\'re passing by, help the community keep the map up to date.';

  @override
  String get detailVoteThanksPresent =>
      'Thanks! You confirmed it\'s still there.';

  @override
  String get detailVoteThanksGone =>
      'Thanks! If others confirm it too, it\'ll disappear from the map.';

  @override
  String get detailVotePresent => 'Yes, still there';

  @override
  String get detailVoteGone => 'It\'s gone';

  @override
  String get detailEventTitle => 'Cleanup event';

  @override
  String detailEventWhen(String day, String time, String name) {
    return '$day at $time · organized by $name';
  }

  @override
  String get detailNoParticipants => 'No one has joined yet: be the first!';

  @override
  String get detailOnlyYou => 'Only you so far';

  @override
  String detailYouAndOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You and $count others',
      one: 'You and 1 other',
    );
    return '$_temp0';
  }

  @override
  String detailParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String get detailSeeAll => 'See all';

  @override
  String detailParticipantsTitle(int count) {
    return 'Participants ($count)';
  }

  @override
  String detailYouName(String name) {
    return 'You, $name';
  }

  @override
  String get detailOrganizerSemantics => 'organizer';

  @override
  String get detailOrganizer => 'Organizer';

  @override
  String detailVoteConfirmedMsg(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return 'Thanks! You confirmed the report (+$_temp0).';
  }

  @override
  String detailVoteUpdatedMsg(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return 'Thanks for the update (+$_temp0).';
  }

  @override
  String get detailCleanupTakenMsg => 'You\'ve taken on this cleanup.';

  @override
  String get detailJoinedMsg => 'You\'re in!';

  @override
  String get detailEventCreatedMsg => 'Event created.';

  @override
  String get detailMarkedCleanedMsg => 'Report marked as cleaned up.';

  @override
  String detailQuotaExceeded(int max) {
    return 'You\'ve reached today\'s limit of $max reports. Thanks for your effort: try again tomorrow!';
  }

  @override
  String get detailMyReportsTitle => 'My reports';

  @override
  String get detailMyReportsSignIn => 'Log in to see your reports.';

  @override
  String get detailMyReportsErrorTitle => 'Reports not available';

  @override
  String get detailMyReportsErrorMessage =>
      'Check your connection and try again.';

  @override
  String get detailMyReportsEmptyTitle => 'You haven\'t sent any reports yet.';

  @override
  String get detailMyReportsEmptyMessage =>
      'Spotted some trash lying around? A photo and the location: it takes 10 seconds.';

  @override
  String get detailMyReportsEmptyNoteLead => 'Your first one is worth 1 point';

  @override
  String get detailMyReportsEmptyNoteText => 'and gets you on the leaderboard';

  @override
  String get detailMyReportsEmptyAction => 'Make your first report';

  @override
  String get detailNotifUpdateFailed => 'Couldn\'t update the notification.';

  @override
  String get detailNotifTitle => 'Notifications';

  @override
  String get detailNotifSignInTitle => 'Log in to see your notifications';

  @override
  String get detailNotifSignInMessage =>
      'Here you\'ll find updates on your reports and the events you\'ve joined.';

  @override
  String get detailNotifErrorTitle => 'Couldn\'t load notifications';

  @override
  String get detailNotifErrorMessage =>
      'Check your connection and reopen the page.';

  @override
  String get detailNotifUnread => 'Unread';

  @override
  String get detailNotifEmptyTitle => 'No notifications';

  @override
  String get detailNotifEmptyMessage =>
      'Updates show up here: when one of your reports gets cleaned up, event reminders and new trash near you.';

  @override
  String get detailNotifUntitled => 'Untitled';

  @override
  String get detailTimeNow => 'now';

  @override
  String detailTimeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String detailTimeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get detailTimeYesterday => 'yesterday';

  @override
  String detailTimeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String detailTimeDate(String day, String month, String year) {
    return '$day/$month/$year';
  }

  @override
  String get detailWeekdaysShort => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get detailMonthsShort =>
      'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';

  @override
  String get mapNavMap => 'Map';

  @override
  String get mapNavLeaderboard => 'Leaderboard';

  @override
  String get mapNavProfile => 'Profile';

  @override
  String get mapNavReport => 'Report';

  @override
  String get mapNavReportSemantics => 'Report a trashpot, plus 1 point';

  @override
  String mapHeaderBadge(String label) {
    return '$label, there\'s something new';
  }

  @override
  String get mapHeaderNotifications => 'Notifications';

  @override
  String mapHeaderPoints(int points) {
    return 'Your points: $points';
  }

  @override
  String get mapGroupToClean => 'To clean';

  @override
  String get mapGroupInProgress => 'In progress';

  @override
  String get mapGroupEvent => 'Event';

  @override
  String get mapGroupCleaned => 'Cleaned';

  @override
  String get mapStatusOpen => 'Open';

  @override
  String get mapStatusWorking => 'Being handled';

  @override
  String get mapStatusClean => 'Clean';

  @override
  String get mapStatusReported => 'Reported';

  @override
  String get mapStatusEventCreated => 'Event created';

  @override
  String get mapStatusCleaning => 'Cleanup in progress';

  @override
  String get mapStatusCleanedUp => 'Cleaned up';

  @override
  String get mapStatusGone => 'Gone';

  @override
  String get mapSizeSmall => 'One bag';

  @override
  String get mapSizeSmallPeople => '1 person';

  @override
  String get mapSizeMedium => 'A few bags';

  @override
  String get mapSizeMediumPeople => '2–3 people';

  @override
  String get mapSizeLarge => 'Lots of bags';

  @override
  String get mapSizeLargePeople => '3+ people';

  @override
  String get mapPlaceBeach => 'Beach';

  @override
  String get mapPlacePark => 'Park';

  @override
  String get mapPlaceRoadside => 'Roadside';

  @override
  String get mapPlaceParking => 'Parking lot';

  @override
  String get mapPlaceRiver => 'Riverside';

  @override
  String get mapWasteAbandoned => 'Dumped trash';

  @override
  String get mapWasteDump => 'Illegal dump';

  @override
  String get mapWasteHazardous => 'Hazardous waste';

  @override
  String get mapWasteGeneric => 'Trash';

  @override
  String get mapAddressFallback => 'Location detected by the device';

  @override
  String get mapCardPending => 'Awaiting approval';

  @override
  String get mapCardToClean => 'To clean';

  @override
  String get mapCardTaken => 'Taken on';

  @override
  String get mapCardCleaning => 'Cleanup in progress';

  @override
  String get mapCardEvent => 'Event';

  @override
  String mapCardEventOn(String day) {
    return 'Event $day';
  }

  @override
  String get mapCardCleaned => 'Clean';

  @override
  String get mapCardGone => 'Gone';

  @override
  String mapCardDistance(String distance) {
    return '$distance away';
  }

  @override
  String mapGpsUnavailableError(String error) {
    return 'GPS unavailable: $error';
  }

  @override
  String get mapNoMapsTitle =>
      'Google Maps is available on Android, iOS and the web.';

  @override
  String get mapNoMapsMessage =>
      'Run the app on an emulator/device or in Chrome to see the map.';

  @override
  String get mapReportsUnavailable => 'Reports unavailable';

  @override
  String get mapCheckConnection => 'Check your connection and try again.';

  @override
  String mapReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String mapSubtitleRecent(String countLabel) {
    return 'Recent: $countLabel · location unavailable';
  }

  @override
  String mapSubtitleWithin(String countLabel, int km) {
    return '$countLabel within $km km';
  }

  @override
  String get mapEmptyFiltered => 'No reports match these filters.';

  @override
  String mapEmptyRadius(int km) {
    return 'No reports within $km km.\nTry widening the radius.';
  }

  @override
  String mapEmptyRadiusFiltered(int km) {
    return 'No reports within $km km with these filters.\nTry widening the radius or picking other statuses.';
  }

  @override
  String get mapSatelliteView => 'Satellite view';

  @override
  String get mapMapView => 'Map view';

  @override
  String get mapCenterOnMe => 'Center on my location';

  @override
  String get mapRecentReports => 'Recent reports';

  @override
  String get mapNearYou => 'Near you';

  @override
  String get mapAllReports => 'All reports';

  @override
  String get mapSeeAll => 'See all';

  @override
  String get mapEmptyTitle => 'Nothing around here';

  @override
  String mapNudgeTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots to clean nearby.',
      one: '1 spot to clean nearby.',
    );
    return '$_temp0';
  }

  @override
  String mapNudgeSemantics(int points, int total) {
    return 'Each cleanup is worth $points points, $total in total.';
  }

  @override
  String mapNudgeWorth(int points) {
    return 'Each cleanup is worth $points points.';
  }

  @override
  String get mapFilterAllStatuses => 'All statuses';

  @override
  String mapFilterStatusCount(int count) {
    return '$count statuses';
  }

  @override
  String get mapRadiusTooltip => 'Search radius';

  @override
  String mapRadiusWithin(int km) {
    return 'Within $km km';
  }

  @override
  String mapRadiusKm(int km) {
    return '$km km';
  }

  @override
  String get mapRadius => 'Radius';

  @override
  String get mapFilterShowAll => 'Show all';

  @override
  String mapFilterSemantics(String label) {
    return 'Filter by status: $label';
  }

  @override
  String get mapReportTitle => 'Report';

  @override
  String mapReadyCount(int ready) {
    return '$ready of 3 ready';
  }

  @override
  String get mapStepPhoto => 'Photo';

  @override
  String get mapStepPosition => 'Location';

  @override
  String get mapStepSize => 'Amount';

  @override
  String get mapStepDone => 'done';

  @override
  String get mapStepTodo => 'to do';

  @override
  String get mapHowMuch => 'How much is there?';

  @override
  String get mapWhatTrash => 'What kind of trash did you find?';

  @override
  String get mapWhereIsIt => 'Where is it?';

  @override
  String get mapParkingNearby => 'Parking nearby?';

  @override
  String get mapDescription => 'Description';

  @override
  String get mapDescriptionHint =>
      'E.g. black bags by the road, near the parking lot';

  @override
  String get mapExtrasTitle => 'Extra info';

  @override
  String get mapExtrasEmpty => 'Type, place, parking, description';

  @override
  String mapExtrasFilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of 4 filled in',
      one: '1 of 4 filled in',
    );
    return '$_temp0';
  }

  @override
  String get mapDuplicateTitle => 'Maybe it\'s already been reported';

  @override
  String mapDuplicateBody(int meters) {
    return 'There\'s already a report still to clean $meters m from here:';
  }

  @override
  String mapDuplicateOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '(and $count more nearby)',
      one: '(and 1 more nearby)',
    );
    return '$_temp0';
  }

  @override
  String get mapDuplicateHint =>
      'If it\'s the same trash, open that one instead of creating a new one.';

  @override
  String get mapDuplicateSendAnyway => 'It\'s a different one, send';

  @override
  String get mapDuplicateOpen => 'Open that one';

  @override
  String get mapPhotoAttached => 'Photo added to the report.';

  @override
  String get mapPhotoPickError => 'Couldn\'t select the photo.';

  @override
  String get mapGpsAcquired => 'GPS location found.';

  @override
  String get mapLocationError =>
      'Couldn\'t get the device\'s current location.';

  @override
  String get mapPhotoAttachedLabel => 'Photo added';

  @override
  String get mapChangePhoto => 'Change photo';

  @override
  String get mapAddPhotoLabel => 'Add a photo of the trash';

  @override
  String get mapTakeOrChoosePhoto => 'Take or choose a photo';

  @override
  String get mapPhotoPrivacyHint =>
      'Only frame the trash: no faces or license plates.';

  @override
  String get mapGpsResolving => 'Getting your location…';

  @override
  String get mapGpsUnavailable => 'Location unavailable';

  @override
  String get mapGpsWait => 'Wait a few seconds';

  @override
  String get mapGpsTapToRetry => 'Tap the crosshair to try again';

  @override
  String mapGpsAccuracy(int meters) {
    return 'GPS, accuracy $meters m';
  }

  @override
  String get mapGpsRefresh => 'Refresh location';

  @override
  String mapNearbyAlready(int meters) {
    return 'There\'s already a report $meters m away.';
  }

  @override
  String get mapNearbyPending =>
      'It\'s awaiting approval: if it\'s the same trash, no need to send another one.';

  @override
  String mapNearbyConfirm(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          'If it\'s the same trash, confirm it: it\'s still worth $points points.',
      one: 'If it\'s the same trash, confirm it: it\'s still worth 1 point.',
    );
    return '$_temp0';
  }

  @override
  String get mapViewReport => 'View report';

  @override
  String get mapSending => 'Sending…';

  @override
  String get mapSendReport => 'Send report';

  @override
  String mapPointsBadge(int points) {
    return '+$points pts';
  }

  @override
  String get mapTakePhoto => 'Take a photo';

  @override
  String get mapChooseFromGallery => 'Choose from gallery';

  @override
  String get mapSubmitted =>
      'Report sent! Everyone will see it after a quick check.';

  @override
  String get mapSubmitFailed => 'Couldn\'t send the report.';

  @override
  String get mapBackendUnavailable =>
      'Backend unavailable: check Firebase and try again.';

  @override
  String get mapErrorPhotoMissing => 'Add a photo of the trash.';

  @override
  String get mapErrorLocationMissing =>
      'Location unavailable: turn on GPS and try again.';

  @override
  String get mapErrorSizeMissing => 'Tell us how much trash there is.';

  @override
  String get mapErrorInvalidPhoto =>
      'Invalid or damaged photo. Pick another one.';

  @override
  String get mapErrorLocationServicesOff =>
      'Location services are turned off on the device.';

  @override
  String get mapErrorLocationDenied => 'Location permission denied.';

  @override
  String get mapGateOffBadge => 'Location off';

  @override
  String get mapGateOffTitle => 'Turn on location';

  @override
  String get mapGateOffMessage =>
      'We need it to show you trash near you and to record where the trash you report is.';

  @override
  String get mapGateOpenSettings => 'Open settings';

  @override
  String get mapGateDeniedBadge => 'Permission missing';

  @override
  String get mapGateDeniedTitle => 'Allow location';

  @override
  String get mapGateDeniedMessage =>
      'To report trash and see what\'s near you, Trashpotting needs permission to access your location.';

  @override
  String get mapGateDeniedAction => 'Allow access';

  @override
  String get mapGateForeverBadge => 'Permission denied';

  @override
  String get mapGateForeverTitle => 'Turn the permission back on';

  @override
  String get mapGateForeverMessage =>
      'In the app settings, go to Permissions → Location and choose \"Allow only while using the app\".';

  @override
  String get mapGatePrivacyNote =>
      'We only use it while you\'re using the app. Others never see where you are.';

  @override
  String get mapGateSignOut => 'Sign out';

  @override
  String get mapSubmittedBadge => 'Awaiting approval';

  @override
  String get mapSubmittedTitle => 'Report sent!';

  @override
  String get mapSubmittedBody =>
      'We\'ll check it as soon as possible. Once it\'s approved it shows up on the map for everyone and people nearby get notified. Until then only you can see it, with an hourglass.';

  @override
  String get mapSubmittedNoteLead => 'Thank you!';

  @override
  String mapSubmittedNoteText(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return 'Once it\'s approved you get $_temp0 on the leaderboard.';
  }

  @override
  String get mapBackToMap => 'Back to the map';

  @override
  String get mapReportAnother => 'Report another trashpot';

  @override
  String get profileLogoutDone => 'You\'re logged out.';

  @override
  String get profileLogoutFailed => 'Couldn\'t log out.';

  @override
  String get profilePhotoUpdated => 'Profile photo updated.';

  @override
  String get profilePhotoNotUpdated => 'Couldn\'t update the photo.';

  @override
  String get profileUser => 'User';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileEmailVerified => 'Email verified';

  @override
  String get profileAdminBadge => 'Admin';

  @override
  String get profileSignInHint =>
      'Sign in to save your reports and notifications.';

  @override
  String get profileFirebaseOff =>
      'Firebase isn\'t active: see the debug tools.';

  @override
  String get profileMyReports => 'My reports';

  @override
  String get profileAdmin => 'Admin';

  @override
  String get profileInstallApp => 'Install the app';

  @override
  String get profileInstallAppSubtitle => 'On your phone\'s home screen';

  @override
  String get profileHelp => 'Help & feedback';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileChangePhoto => 'Change profile photo';

  @override
  String get profileFirstStepsTitle => 'Start making a difference';

  @override
  String get profileFirstStepsSubtitle =>
      'Complete your first steps and climb the leaderboard.';

  @override
  String get profileStepVerifyEmail => 'Verify your email';

  @override
  String get profileStepAccountActive => 'Account active';

  @override
  String get profileStepOpenLink => 'Open the link we sent you';

  @override
  String get profileStepFirstReport => 'Make your first report';

  @override
  String get profileStepFirstReportSubtitle =>
      'A photo and the location, 10 seconds';

  @override
  String get profileStepFirstCleanup => 'Complete your first cleanup';

  @override
  String get profileStepFirstCleanupSubtitle => 'Pick one from the map';

  @override
  String get profileReportNow => 'Report now';

  @override
  String profileStepDoneSemantics(String title) {
    return '$title: done';
  }

  @override
  String profileStepTodoSemantics(String title) {
    return '$title: to do';
  }

  @override
  String get profileStepDone => 'Done';

  @override
  String profilePointsBadge(int points) {
    return '+$points pts';
  }

  @override
  String get profileContribution => 'Your contribution';

  @override
  String profileStatReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reports',
      one: 'report',
    );
    return '$_temp0';
  }

  @override
  String profileStatCleanups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cleanups',
      one: 'cleanup',
    );
    return '$_temp0';
  }

  @override
  String get profileStatPoints => 'points';

  @override
  String get profileStatsUnavailable => 'Stats unavailable';

  @override
  String get profileLbYou => 'You';

  @override
  String get profileLbYouLower => 'you';

  @override
  String profileLbYouName(String name) {
    return 'You, $name';
  }

  @override
  String get profileLbUnavailable => 'Leaderboard unavailable';

  @override
  String get profileLbUnavailableLater =>
      'Leaderboard unavailable. Try again later.';

  @override
  String get profileCheckConnection => 'Check your connection and try again.';

  @override
  String get profileLbBeFirst => 'Be the first to report!';

  @override
  String get profileLbPodiumOpen => 'There\'s still room on the podium!';

  @override
  String get profileLbPodiumFull => 'The podium is full!';

  @override
  String get profileLbUpdatesEachReport =>
      'The leaderboard updates with every report.';

  @override
  String get profileLbJoinHint =>
      'Report or clean up an area to join the leaderboard.';

  @override
  String get profileLbNoOthers => 'No one else on the leaderboard yet.';

  @override
  String get profileLbLeading => 'You\'re in the lead, keep it up!';

  @override
  String get profileLbFirstReportHint =>
      'Make your first report to join the leaderboard';

  @override
  String get profileLbKeepGoing => 'Keep it up!';

  @override
  String profileLbClimbOneReport(String name) {
    return '1 report and you pass $name';
  }

  @override
  String profileLbClimbOneCleanup(String name) {
    return '1 cleanup and you pass $name';
  }

  @override
  String profileLbClimbPoints(int missing, String name) {
    return '$missing points and you pass $name';
  }

  @override
  String get profileLbTitle => 'Leaderboard';

  @override
  String get profileLbSubtitle => 'Who\'s done the most for the area';

  @override
  String profileLbRankSemantics(int rank, String name, int points) {
    return 'Rank $rank, $name, $points points';
  }

  @override
  String profileLbReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get profileLbPointsUnit => 'points';

  @override
  String profileLbRankShort(int rank) {
    return '#$rank';
  }

  @override
  String get profileLbPtUnit => ' pts';

  @override
  String profileLbMyPosition(int rank, int points, String hint) {
    return 'Your rank: #$rank, $points points. $hint';
  }

  @override
  String get profileSettingsNotifications => 'Notifications';

  @override
  String get profileSettingsNearby => 'Reports near me';

  @override
  String get profileSettingsNearbySubtitle =>
      'At most one a day, within 5 km of where you last opened the app.';

  @override
  String get profileSettingsNotificationsNote =>
      'You\'ll always get a notification when one of your reports is cleaned up and the day before events you\'re joining. You can turn off all notifications in Android settings.';

  @override
  String get profileThemeSection => 'Appearance';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileThemeSystem => 'Automatic (system)';

  @override
  String get profileAccountDeleted => 'Account deleted.';

  @override
  String get profileAccountDeleteFailed => 'Couldn\'t delete the account.';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountSubtitle => 'Permanently delete your account';

  @override
  String get profileDeleteAccountBody =>
      'This can\'t be undone.\n\nYour account and your spot on the leaderboard will be deleted. Your reports will stay on the map anonymously.\n\nEnter your password to confirm.';

  @override
  String get profilePassword => 'Password';

  @override
  String get profileShowPassword => 'Show password';

  @override
  String get profileHidePassword => 'Hide password';

  @override
  String get profileFaqVerifyQ =>
      'Why doesn\'t my report show up on the map right away?';

  @override
  String get profileFaqVerifyA =>
      'Every new report is checked before it\'s published. While it\'s awaiting approval only you can see it, with an hourglass; once it\'s approved you get your point and people nearby get notified.';

  @override
  String get profileFaqStatesQ => 'What do the report statuses mean?';

  @override
  String get profileFaqStatesA =>
      '\"Awaiting approval\": just sent. \"To clean\": published on the map. \"In progress\": someone is taking care of it or an event is planned. \"Cleaned up\": removed, with a final photo. If enough people say it\'s gone, it disappears from the map.';

  @override
  String get profileFaqPointsQ => 'How do I earn leaderboard points?';

  @override
  String get profileFaqPointsA =>
      'Report approved: 1 point. Cleanup completed (with the final photo): 2 points. Answering \"Is it still there?\" on a nearby report: 1 point.';

  @override
  String get profileFaqPhotosQ => 'Who can see my photos?';

  @override
  String get profileFaqPhotosA =>
      'While the report is awaiting approval, the photo is private. After approval it\'s visible to everyone using the app. Only photograph the trash: photos with recognizable faces or license plates won\'t be approved.';

  @override
  String get profileFaqLocationQ => 'Why do you need my location?';

  @override
  String get profileFaqLocationA =>
      'To put the report in the right spot and show you the ones near you. You\'ll find the details in the privacy policy, below.';

  @override
  String get profileFaqCostQ => 'How much does it cost?';

  @override
  String get profileFaqCostA => 'Nothing: Trashpotting is free and ad-free.';

  @override
  String get profileFaqDeleteQ => 'Can I delete one of my reports?';

  @override
  String get profileFaqDeleteA =>
      'Not directly from the app: if something is wrong, write to us. If you delete your account (Profile → Settings → Delete account), your reports stay on the map anonymously.';

  @override
  String get profileFeedbackSubject => 'Trashpotting feedback';

  @override
  String profileFeedbackBody(String version, String uid) {
    return '\n\n---\nApp version: $version\nUser ID: $uid';
  }

  @override
  String profileNoMailApp(String email) {
    return 'No email app found. Write to us at $email';
  }

  @override
  String get profileFaqSection => 'FAQ';

  @override
  String get profileContactsSection => 'Contacts and documents';

  @override
  String get profileWriteToUs => 'Write to us';

  @override
  String get profileWriteToUsSubtitle => 'Questions, problems or ideas';

  @override
  String get profilePrivacyPolicy => 'Privacy policy';

  @override
  String get profileTerms => 'Terms of use';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminNewReports => 'New reports';

  @override
  String get adminToApprove => 'To approve';

  @override
  String get adminToApproveSubtitle => 'Photos and details to check';

  @override
  String adminPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
      zero: 'None waiting',
    );
    return '$_temp0';
  }

  @override
  String get adminLists => 'Lists';

  @override
  String get adminAllTrashpots => 'All trashpots';

  @override
  String get adminAllTrashpotsSubtitle => 'Newest first, with status filters';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminUsersSubtitle => 'Email, points, reports, blocking';

  @override
  String get adminModeration => 'Moderation';

  @override
  String get adminModerationTile => 'Content and blocked users';

  @override
  String get adminModerationTileSubtitle => 'Flagged by users, gone, blocked';

  @override
  String get adminPushOn => 'Notifications are on for this device.';

  @override
  String get adminPushBlocked =>
      'Your browser blocked notifications: turn them back on in the site settings.';

  @override
  String get adminPushUnavailable =>
      'Notifications aren\'t available here. On iPhone, add the app to your Home Screen first.';

  @override
  String get adminPushTile => 'Alerts on this device';

  @override
  String get adminPushChecking => 'Checking…';

  @override
  String get adminPushTileOn => 'On: we\'ll alert you about every new report';

  @override
  String get adminPushTileBlocked =>
      'Blocked by the browser: turn them back on from the site';

  @override
  String get adminPushTileOff => 'Tap to get an alert for every report';

  @override
  String get adminPushTileUnsupported => 'Not available in this browser';

  @override
  String get adminQueueUnavailable => 'Queue unavailable';

  @override
  String get adminNothingToApprove => 'Nothing to approve';

  @override
  String get adminNothingToApproveMessage => 'New reports show up here.';

  @override
  String get adminDeletedAccount => 'deleted account';

  @override
  String adminAuthor(String name) {
    return 'Author: $name';
  }

  @override
  String get adminReject => 'Reject';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminNoUsers => 'No users';

  @override
  String get adminNoUsersMessage => 'New sign-ups show up here.';

  @override
  String adminUserUnblocked(String name) {
    return '$name unblocked.';
  }

  @override
  String adminUserJoined(String date) {
    return 'Joined $date';
  }

  @override
  String adminUserLastSignIn(String date) {
    return 'last sign-in $date';
  }

  @override
  String profilePointsShort(int points) {
    return '$points pts';
  }

  @override
  String get adminEmailToVerify => 'Email not verified';

  @override
  String get adminBlocked => 'Blocked';

  @override
  String get adminUnblock => 'Unblock';

  @override
  String get adminBlock => 'Block';

  @override
  String get adminFilterAll => 'All';

  @override
  String get adminFilterPending => 'Pending approval';

  @override
  String get adminFilterToClean => 'To clean';

  @override
  String get adminFilterInProgress => 'In progress';

  @override
  String get adminFilterEvent => 'Event';

  @override
  String get adminFilterCleaned => 'Cleaned';

  @override
  String get adminFilterGone => 'Gone';

  @override
  String get adminNoReports => 'No reports';

  @override
  String get adminNoReportsForFilter => 'Nothing matches this filter.';

  @override
  String get adminTabFlagged => 'Flagged';

  @override
  String get adminTabGone => 'Gone';

  @override
  String get adminTabBlocked => 'Blocked';

  @override
  String get adminLoadReportsError => 'Couldn\'t load the reports.';

  @override
  String get adminNoFlags => 'Nothing to review.';

  @override
  String get adminReportAlreadyRemoved => 'Report already removed';

  @override
  String get adminOpen => 'Open';

  @override
  String get adminFlagsArchived => 'Flags archived.';

  @override
  String get adminArchive => 'Archive';

  @override
  String get adminIgnore => 'Ignore';

  @override
  String get adminRemove => 'Remove';

  @override
  String get adminBlockAuthor => 'Block author';

  @override
  String get adminNoGone => 'No reports marked as gone.';

  @override
  String adminGoneVotes(int gone, int confirmations) {
    return '$gone \"it\'s gone\" · $confirmations confirmations';
  }

  @override
  String get adminReportRestored => 'Report put back on the map.';

  @override
  String get adminRestore => 'Restore';

  @override
  String get adminLoadBlockedError => 'Couldn\'t load blocked users.';

  @override
  String get adminNoBlocked => 'No blocked users.';

  @override
  String adminBlockedOn(String date) {
    return 'Blocked on $date';
  }

  @override
  String get adminFlagReasonInappropriate => 'Inappropriate photo or text';

  @override
  String get adminFlagReasonSpam => 'Spam or fake report';

  @override
  String get adminReasonRecognizable => 'Recognizable people or license plates';

  @override
  String get adminFlagReasonPersonalData => 'Other personal data visible';

  @override
  String get adminFlagReasonOther => 'Other';

  @override
  String get adminRemoveReportTitle => 'Remove the report?';

  @override
  String get adminRemoveReportMessage =>
      'It will disappear from the map for everyone and its photos will be deleted. A copy stays in the moderation archive.';

  @override
  String get adminReportRemoved => 'Report removed.';

  @override
  String get adminCantBlockSelf => 'You can\'t block your own account.';

  @override
  String get adminBlockAuthorTitle => 'Block the author?';

  @override
  String get adminBlockAuthorMessage =>
      'They won\'t be able to post reports, join cleanups or earn points. You can unblock them anytime from Admin → Moderation → Blocked.';

  @override
  String get adminUserBlocked => 'User blocked.';

  @override
  String get adminAlreadyFlagged =>
      'You\'ve already flagged this content. Thanks!';

  @override
  String get adminFlagSent => 'Thanks, a moderator will review it.';

  @override
  String get adminFlagTitle => 'Flag content';

  @override
  String get adminFlagDetails => 'Details (optional)';

  @override
  String get adminSend => 'Send';

  @override
  String get adminRejectReasonNoTrash => 'The photo doesn\'t show any trash';

  @override
  String get adminRejectReasonUnsuitable => 'Unsuitable photo';

  @override
  String get adminRejectReasonDuplicate => 'Duplicate report';

  @override
  String get adminReportApproved => 'Report approved: now everyone can see it.';

  @override
  String get adminReportRejected => 'Report rejected.';

  @override
  String get adminRejectTitle => 'Reject the report?';

  @override
  String get adminRejectMessage =>
      'It will be deleted along with the photo. The author will get a notification with the reason.';

  @override
  String get profileOperationFailed => 'That didn\'t work.';

  @override
  String get profileListUnavailable => 'List unavailable';

  @override
  String get profileLoadMore => 'Load more';

  @override
  String get profileLoadingInProgress => 'Loading';

  @override
  String profileButtonBusy(String label) {
    return '$label, in progress';
  }

  @override
  String get profileSuperadminBadge => 'Superadmin';

  @override
  String get adminUsersSubtitleAdmin => 'Points, reports, blocking';

  @override
  String get adminUsersSubtitleSuper =>
      'Email, points, reports, blocking, roles';

  @override
  String get adminMakeAdmin => 'Make admin';

  @override
  String get adminRevokeAdmin => 'Revoke admin';

  @override
  String adminMakeAdminTitle(String name) {
    return 'Make $name an admin?';
  }

  @override
  String get adminMakeAdminMessage =>
      'They\'ll be able to approve and reject reports, delete and restore trashpots and block users. They won\'t see users\' emails and can\'t manage other admins.';

  @override
  String adminRevokeAdminTitle(String name) {
    return 'Revoke $name\'s admin role?';
  }

  @override
  String get adminRevokeAdminMessage =>
      'They\'ll lose admin powers right away. Actions already taken stay in the log.';

  @override
  String adminRoleGranted(String name) {
    return '$name is now an admin.';
  }

  @override
  String adminRoleRevoked(String name) {
    return '$name is no longer an admin.';
  }

  @override
  String get adminSuperadminTag => 'Superadmin';

  @override
  String get adminLog => 'Action log';

  @override
  String get adminLogSubtitle => 'What the admins did';

  @override
  String get adminLogEmpty => 'No actions yet';

  @override
  String get adminLogEmptyMessage =>
      'Admin approvals, removals, blocks and appointments will show up here.';

  @override
  String get adminLogSomeone => 'An admin';

  @override
  String get adminLogApprove => 'approved';

  @override
  String get adminLogReject => 'rejected';

  @override
  String get adminLogRemove => 'deleted';

  @override
  String get adminLogRestore => 'restored';

  @override
  String get adminLogBlock => 'blocked';

  @override
  String get adminLogUnblock => 'unblocked';

  @override
  String get adminLogGrantAdmin => 'made admin';

  @override
  String get adminLogRevokeAdmin => 'revoked admin role from';

  @override
  String get adminLogUnknown => 'acted on';

  @override
  String adminLogReason(String reason) {
    return 'Reason: $reason';
  }
}
