import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/features/home/presentation/widgets/notification_bell.dart';

import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('opens on the home tab with the four tabs in the bottom bar', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    expect(find.byType(AmansiNavBar), findsOneWidget);
    for (final label in ['Accueil', 'Commandes', 'Gains', 'Profil']) {
      expect(find.descendant(of: find.byType(AmansiNavBar), matching: find.text(label)), findsOneWidget);
    }
    expect(find.text('Aujourd\'hui'), findsOneWidget);
  });

  testWidgets('switches between the tabs', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Commandes')));
    await settle(tester);
    expect(find.text('Aucune livraison en cours.'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Gains')));
    await settle(tester);
    expect(find.text('Gains aujourd\'hui'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Profil')));
    await settle(tester);
    expect(find.text('Mon profil'), findsOneWidget);
    expect(find.text('Moussa Diarra'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Accueil')));
    await settle(tester);
    expect(find.text('Aujourd\'hui'), findsOneWidget);
  });

  testWidgets('the bell in the header opens the notifications', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    await tester.tap(find.descendant(of: find.byType(NotificationBell), matching: find.byType(AmansiCircleButton)));
    await settle(tester);

    expect(find.text('Vous êtes à jour.'), findsOneWidget);
  });

  testWidgets('keeps the driver location flowing while online', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    await tester.pump(const Duration(seconds: 31));

    expect(app.repository.calls.where((call) => call.startsWith('reportLocation')), isNotEmpty);
  });

  testWidgets('returning to the earnings tab fetches fresh data instead of showing a stale cache', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Gains')));
    await settle(tester);
    final summaryCallsAfterFirstVisit = app.earnings.calls.where((call) => call.startsWith('summary:')).length;
    final transactionCallsAfterFirstVisit = app.earnings.calls.where((call) => call.startsWith('transactions:')).length;

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Accueil')));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Gains')));
    await settle(tester);

    expect(
      app.earnings.calls.where((call) => call.startsWith('summary:')).length,
      greaterThan(summaryCallsAfterFirstVisit),
    );
    expect(
      app.earnings.calls.where((call) => call.startsWith('transactions:')).length,
      greaterThan(transactionCallsAfterFirstVisit),
    );
  });

  testWidgets('returning to the orders tab fetches the current delivery again', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Commandes')));
    await settle(tester);
    final callsAfterFirstVisit = app.repository.calls.where((call) => call == 'currentDelivery').length;

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Accueil')));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Commandes')));
    await settle(tester);

    expect(app.repository.calls.where((call) => call == 'currentDelivery').length, greaterThan(callsAfterFirstVisit));
  });

  testWidgets('returning to the home tab refreshes the presence, the offer and the day summary', (tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);
    final daySummaryCallsAfterFirstVisit = app.repository.calls.where((call) => call == 'daySummary').length;

    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Gains')));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AmansiNavBar), matching: find.text('Accueil')));
    await settle(tester);

    expect(
      app.repository.calls.where((call) => call == 'daySummary').length,
      greaterThan(daySummaryCallsAfterFirstVisit),
    );
  });

  testWidgets('works on iOS with the Cupertino navigation look', (tester) async {
    final ios = RiderTestApp(platform: TargetPlatform.iOS);
    await ios.pump(tester, const RiderShell());
    await settle(tester);

    expect(find.byType(AmansiNavBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(CupertinoButton), findsWidgets);
  });
}
