import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashpotting_v3/models/trashpot_report.dart';
import 'package:trashpotting_v3/repositories/admin_repository.dart';
import 'package:trashpotting_v3/repositories/moderation_repository.dart';
import 'package:trashpotting_v3/repositories/user_profile_repository.dart';
import 'package:trashpotting_v3/screens/admin_trashpot_screen.dart';
import 'package:trashpotting_v3/screens/admin_utenti_screen.dart';
import 'package:trashpotting_v3/state/app_session.dart';

/// Due pagine di segnalazioni (la seconda è l'ultima) e un utente.
class _FakeAdminRepository implements AdminRepository {
  final requests = <({AdminReportFilter filter, Object? cursor})>[];

  @override
  Future<AdminPage<TrashpotReport>> fetchReports({
    required AdminReportFilter filter,
    Object? cursor,
  }) async {
    requests.add((filter: filter, cursor: cursor));
    if (filter == AdminReportFilter.sparite) {
      return const AdminPage(items: [], cursor: null);
    }
    final page = cursor == null ? 1 : 2;
    return AdminPage(
      items: [_report('Pagina $page')],
      cursor: page == 1 ? 'dopo-pagina-1' : null,
    );
  }

  @override
  Future<AdminPage<AdminUser>> fetchUsers({Object? cursor}) async {
    return AdminPage(
      items: [
        AdminUser(
          uid: 'u1',
          username: 'Giulia',
          email: 'giulia@example.com',
          createdAt: DateTime(2026, 11, 2),
          points: 7,
          reports: 3,
          blocked: true,
        ),
      ],
      cursor: null,
    );
  }
}

TrashpotReport _report(String title) => TrashpotReport(
  id: title,
  title: title,
  address: 'Via Roma 1',
  status: TrashpotStatus.segnalata,
  lat: 43.9,
  lng: 12.9,
);

class _FakeUserProfileRepository implements UserProfileRepository {
  @override
  Future<bool> hasCompletedOnboarding(String uid) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Widget child) => AppSessionScope(
  session: AppSession(
    firebaseReady: true,
    initialUserId: 'admin',
    bindAuthStream: false,
    userProfileRepository: _FakeUserProfileRepository(),
  ),
  child: MaterialApp(home: child),
);

void main() {
  testWidgets('trashpot: "Carica altri" chiede la pagina successiva', (
    tester,
  ) async {
    final repo = _FakeAdminRepository();
    await tester.pumpWidget(_host(AdminTrashpotScreen(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Pagina 1'), findsOneWidget);

    await tester.tap(find.text('Carica altri'));
    await tester.pumpAndSettle();
    expect(find.text('Pagina 2'), findsOneWidget);
    expect(repo.requests.last.cursor, 'dopo-pagina-1');
    // Ultima pagina: il pulsante sparisce.
    expect(find.text('Carica altri'), findsNothing);
  });

  testWidgets('trashpot: cambiando filtro l\'elenco riparte', (tester) async {
    final repo = _FakeAdminRepository();
    await tester.pumpWidget(_host(AdminTrashpotScreen(repository: repo)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sparite'));
    await tester.tap(find.text('Sparite'));
    await tester.pumpAndSettle();
    expect(repo.requests.last.filter, AdminReportFilter.sparite);
    expect(repo.requests.last.cursor, isNull);
    expect(find.text('Nessuna segnalazione'), findsOneWidget);
  });

  testWidgets('utenti: email, punti, segnalazioni e stato', (tester) async {
    await tester.pumpWidget(
      _host(
        AdminUtentiScreen(
          repository: _FakeAdminRepository(),
          moderationRepository: ModerationRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Giulia'), findsOneWidget);
    expect(find.text('giulia@example.com'), findsOneWidget);
    expect(find.text('7 pt'), findsOneWidget);
    expect(find.text('3 segnalazioni'), findsOneWidget);
    expect(find.text('Bloccato'), findsOneWidget);
    expect(find.byTooltip('Sblocca'), findsOneWidget);
  });
}
