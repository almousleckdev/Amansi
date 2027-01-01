import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/table_cards/data/card_size.dart';
import 'package:vendor_app/features/table_cards/presentation/screens/cards_preview_screen.dart';
import 'package:vendor_app/features/table_cards/presentation/screens/print_cards_screen.dart';

import '../../support/test_bookings.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() {
    app = VendorTestApp(signedIn: true);
    app.bookingSetup.tables = [for (var number = 1; number <= 6; number++) testDiningTable(number)];
  });

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openTables(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Tables et QR codes'));
  }

  Future<void> openAdd(WidgetTester tester) async {
    await openTables(tester);
    await tap(tester, find.text('Ajouter des tables'));
  }

  Future<void> numbers(WidgetTester tester, String first, String last) async {
    await tester.enterText(find.byType(EditableText).at(0), first);
    await tester.enterText(find.byType(EditableText).at(1), last);
    await tester.pumpAndSettle();
  }

  bool canPress(WidgetTester tester) => tester.widget<AmansiButton>(find.byType(AmansiButton).last).onPressed != null;

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  testWidgets('many tables are created at once, then their cards are ready to print', (tester) async {
    await openAdd(tester);
    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, '7');
    expect(canPress(tester), isFalse);
    await numbers(tester, '5', '20');
    expect(find.textContaining('14 nouvelles tables.'), findsOneWidget);
    expect(find.textContaining('gardent leur QR code'), findsOneWidget);
    await tap(tester, find.text('Terrasse'));
    await tap(tester, find.text('Créer 14 tables et leurs QR codes'));

    expect(app.bookingSetup.changes, ['add 5-20 4 Terrasse']);
    expect(find.byType(PrintCardsScreen), findsOneWidget);
    expect(find.text('14 tables sur 20'), findsOneWidget);
    await letMessageGo(tester);
    await tap(tester, find.text('Voir les 4 pages'));
    expect(app.printer.cards.map((card) => card.label).take(2), ['Table 7', 'Table 8']);
    expect(app.printer.size, CardSize.medium);
  }, variant: phones);

  testWidgets('another number of seats and another place are written', (tester) async {
    await openAdd(tester);
    await numbers(tester, '7', '8');
    await tap(tester, find.text('Autre').first);
    await tap(tester, find.byKey(AmansiQuantityStepper.incrementKey));
    await tap(tester, find.text('Autre').last);
    await tester.enterText(find.byType(EditableText).last, 'Étage');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Créer 2 tables et leurs QR codes'));

    expect(app.bookingSetup.changes, ['add 7-8 5 Étage']);
    await letMessageGo(tester);
  });

  testWidgets('numbers that are all used, backwards or too many are not sent', (tester) async {
    await openAdd(tester);
    for (final (first, last, message) in [
      ('1', '6', 'Ces tables existent déjà.'),
      ('9', '7', '200 tables au plus'),
      ('7', '207', '200 tables au plus'),
      ('0', '7', '200 tables au plus'),
    ]) {
      await numbers(tester, first, last);
      expect(find.textContaining(message), findsOneWidget, reason: '$first-$last');
      expect(canPress(tester), isFalse, reason: '$first-$last');
    }
  });

  testWidgets('the cards chosen are printed or shared, in the size chosen', (tester) async {
    await openTables(tester);
    await tap(tester, find.text('Imprimer les QR codes'));
    expect(find.text('6 tables sur 6'), findsOneWidget);
    await tap(tester, find.text('Ne rien choisir'));
    expect(canPress(tester), isFalse);
    await tap(tester, find.byKey(const ValueKey('table-3')));
    await tap(tester, find.byKey(const ValueKey('table-5')));
    await tap(tester, find.text('Grande'));
    await tap(tester, find.text('Voir les 2 pages'));

    expect(find.byType(CardsPreviewScreen), findsOneWidget);
    expect(app.printer.cards.map((card) => card.label), ['Table 3', 'Table 5']);
    expect(app.printer.cards.last.link, 'https://naddinaexpress.com/t/code5');
    expect(app.printer.size, CardSize.large);
    expect(app.printer.restaurant, isNotEmpty);
    await tap(tester, find.text('Imprimer'));
    await tap(tester, find.text('Partager le PDF'));
    expect(app.printer.sent, ['print QR codes des tables', 'share QR codes des tables']);
  }, variant: phones);

  testWidgets('the pages are saved in the photos of the phone, and a refusal is explained', (tester) async {
    await openTables(tester);
    await tap(tester, find.text('Imprimer les QR codes'));
    await tap(tester, find.text('Voir les 2 pages'));
    await tester.tap(find.text('Enregistrer dans mes photos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(app.printer.sent, ['save QR codes des tables']);
    expect(find.text('2 images enregistrées dans vos photos.'), findsOneWidget);
    await letMessageGo(tester);

    app.printer.photosAllowed = false;
    await tester.tap(find.text('Enregistrer dans mes photos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining("Autorisez l'accès aux photos"), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('the code of one table is saved in one tap', (tester) async {
    await openTables(tester);
    await tap(tester, find.byKey(const ValueKey('table-1')));
    await tester.tap(find.text('Enregistrer dans mes photos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(app.printer.sent, ['save Table 1']);
    expect(app.printer.cards.single.link, 'https://naddinaexpress.com/t/code1');
    expect(app.printer.size, CardSize.large);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('a printer that fails is explained', (tester) async {
    app.printer.failure = Exception('no printer');
    await openTables(tester);
    await tap(tester, find.text('Imprimer les QR codes'));
    await tap(tester, find.text('Voir les 2 pages'));
    await tester.tap(find.text('Imprimer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining("Cela n'a pas marché."), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('the code of a table is replaced only after a confirmation', (tester) async {
    await openTables(tester);
    await tap(tester, find.byKey(const ValueKey('table-1')));
    await tap(tester, find.text('Changer le QR code'));
    expect(find.text('Changer le QR code de la table 1 ?'), findsOneWidget);
    await tap(tester, find.text('Annuler'));
    expect(app.bookingSetup.changes, isEmpty);

    await tap(tester, find.byKey(const ValueKey('table-1')));
    await tap(tester, find.text('Changer le QR code'));
    await tap(tester, find.text('Changer'));
    expect(app.bookingSetup.changes, ['replace table-1']);
    await letMessageGo(tester);

    await tap(tester, find.byKey(const ValueKey('table-1')));
    await tap(tester, find.text('Imprimer la carte'));
    await tap(tester, find.text('Voir la page'));
    expect(app.printer.cards.single.link, 'https://naddinaexpress.com/t/code1new');
  }, variant: phones);

  testWidgets('everything fits a small phone with large letters', (tester) async {
    await openTables(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Ajouter des tables'));
    await numbers(tester, '7', '9');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tap(tester, find.textContaining('Créer 3 tables'));
    await letMessageGo(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tap(tester, find.textContaining('Voir la page'));
    expect(find.byType(CardsPreviewScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: phones);
}
