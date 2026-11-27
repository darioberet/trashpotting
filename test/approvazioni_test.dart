import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashpotting_v3/models/trashpot_report.dart';
import 'package:trashpotting_v3/repositories/moderation_repository.dart';
import 'package:trashpotting_v3/repositories/user_profile_repository.dart';
import 'package:trashpotting_v3/screens/approvazioni_screen.dart';
import 'package:trashpotting_v3/services/photo_upload_service.dart';
import 'package:trashpotting_v3/state/app_session.dart';
import 'package:trashpotting_v3/widgets/moderation_actions.dart';
import 'package:trashpotting_v3/widgets/report_card.dart';

/// Coda e decisioni in memoria: il costruttore della classe vera non tocca
/// Firebase, quindi basta sovrascrivere i metodi usati.
class _FakeModeration extends ModerationRepository {
  _FakeModeration(this.pending);

  final List<TrashpotReport> pending;
  final reviews = <({String reportId, bool approve, String? reason})>[];

  @override
  Stream<List<TrashpotReport>> watchPendingReports() => Stream.value(pending);

  @override
  Future<void> reviewReport({
    required String reportId,
    required bool approve,
    String? reason,
  }) async {
    reviews.add((reportId: reportId, approve: approve, reason: reason));
  }
}

class _FakePhotos implements PhotoUploadService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserProfileRepository implements UserProfileRepository {
  @override
  Future<bool> hasCompletedOnboarding(String uid) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _pending = TrashpotReport(
  id: 'r1',
  title: 'Sacchi vicino al fiume',
  address: 'Via Roma 1, Pesaro',
  status: TrashpotStatus.segnalata,
  lat: 43.9,
  lng: 12.9,
  typeLabel: 'Rifiuti abbandonati',
  pendingApproval: true,
);

Widget _host(Widget child) {
  final session = AppSession(
    firebaseReady: true,
    initialUserId: 'admin',
    bindAuthStream: false,
    userProfileRepository: _FakeUserProfileRepository(),
  );
  return AppSessionScope(
    session: session,
    child: MaterialApp(home: child),
  );
}

void main() {
  // Schermo da telefono: la card con foto 4:3 non sta in 800x600.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(412 * 3, 915 * 3);
    view.devicePixelRatio = 3;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('coda vuota', (tester) async {
    await tester.pumpWidget(
      _host(
        ApprovazioniScreen(
          moderationRepository: _FakeModeration([]),
          photoUploadService: _FakePhotos(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Niente da approvare'), findsOneWidget);
  });

  testWidgets('Approva chiama la funzione con approve: true', (tester) async {
    final moderation = _FakeModeration([_pending]);
    await tester.pumpWidget(
      _host(
        ApprovazioniScreen(
          moderationRepository: moderation,
          photoUploadService: _FakePhotos(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sacchi vicino al fiume'), findsOneWidget);

    await tester.tap(find.text('Approva'));
    await tester.pumpAndSettle();
    expect(moderation.reviews.single.approve, isTrue);
    expect(moderation.reviews.single.reportId, 'r1');
  });

  testWidgets('Rifiuta chiede il motivo e lo invia', (tester) async {
    final moderation = _FakeModeration([_pending]);
    await tester.pumpWidget(
      _host(
        ApprovazioniScreen(
          moderationRepository: moderation,
          photoUploadService: _FakePhotos(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rifiuta'));
    await tester.pumpAndSettle();
    expect(find.text('Rifiutare la segnalazione?'), findsOneWidget);

    await tester.tap(find.text(rejectReasons[1]));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Rifiuta'));
    await tester.pumpAndSettle();
    expect(moderation.reviews.single.approve, isFalse);
    expect(moderation.reviews.single.reason, rejectReasons[1]);
  });

  testWidgets('la scheda di una segnalazione in attesa lo dice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportCard(report: _pending, onTap: () {}),
        ),
      ),
    );
    expect(find.text('In approvazione'), findsOneWidget);
    expect(find.text('Da pulire'), findsNothing);
  });
}
