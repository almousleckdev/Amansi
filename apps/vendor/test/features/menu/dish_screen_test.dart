import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/menu/presentation/screens/choice_screen.dart';
import 'package:vendor_app/features/menu/presentation/screens/dish_screen.dart';

import '../../support/test_menu.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String label) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await app.open(tester);
    await tap(tester, find.text('Menu'));
    await tap(tester, find.text(label));
  }

  Future<void> write(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await tester.pumpAndSettle();
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  final deleteButton = find.descendant(of: find.byType(AmansiAppBar), matching: find.byType(AmansiIconButton)).last;

  bool canSave(WidgetTester tester) => tester.widget<ActionButton>(find.byType(ActionButton)).onPressed != null;

  testWidgets('a new dish is added, then its options open', (tester) async {
    await open(tester, 'Ajouter');
    expect(canSave(tester), isFalse);
    expect(find.text('Ajouter une option'), findsNothing);

    await write(tester, 0, 'Tiep');
    await write(tester, 1, '2000 F');
    await tap(tester, find.text('Choisir une catégorie'));
    await tap(tester, find.text('Plats cuisinés'));
    await tap(tester, find.widgetWithText(AmansiFilterChip, 'Boissons'));
    await tap(tester, find.bySemanticsLabel('Ajouter une photo'));
    await tap(tester, find.text('Enregistrer'));

    expect(app.menu.changes, ['create Tiep', 'addPhoto tiep', 'join boissons']);
    expect(app.menu.savedDetails.single.price, cfa(2000));
    expect(app.documents.photoLimits, [6]);
    expect(canSave(tester), isFalse);
    expect(find.text('Ajouter une option'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('several photos are picked at once, never more than the dish can hold', (tester) async {
    app.documents.photosPicked = 4;
    await open(tester, 'Ajouter');
    await tap(tester, find.bySemanticsLabel('Ajouter une photo'));
    await tap(tester, find.bySemanticsLabel('Ajouter une photo'));

    expect(app.documents.photoLimits, [6, 2]);
    expect(find.bySemanticsLabel('Ajouter une photo'), findsNothing);
  });

  testWidgets('an edited price is saved and the list shows it', (tester) async {
    await open(tester, 'Mafé');
    await write(tester, 1, '2750');
    await tap(tester, find.text('Enregistrer'));

    expect(app.menu.changes, ['update mafé']);
    expect(find.byType(DishScreen), findsNothing);
    expect(find.textContaining('750 FCFA', findRichText: true), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a failed save keeps the form and what was typed', (tester) async {
    app.menu.failures['update'] = const ApiException(kind: ApiErrorKind.network);
    await open(tester, 'Mafé');
    await write(tester, 1, '2750');
    await tap(tester, find.text('Enregistrer'));

    expect(find.byType(DishScreen), findsOneWidget);
    expect(find.text('2750'), findsOneWidget);
    expect(canSave(tester), isTrue);
    await letMessageGo(tester);
  });

  testWidgets('leaving with unsaved changes is confirmed', (tester) async {
    await open(tester, 'Mafé');
    await write(tester, 0, 'Mafé royal');
    await tap(tester, find.byType(AmansiBackButton));
    expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
    await tap(tester, find.text('Continuer'));
    expect(find.byType(DishScreen), findsOneWidget);

    await tap(tester, find.byType(AmansiBackButton));
    await tap(tester, find.text('Quitter'));
    expect(find.byType(DishScreen), findsNothing);
    expect(app.menu.changes, isEmpty);
  }, variant: bothPlatforms);

  testWidgets('leaving an untouched dish asks nothing', (tester) async {
    await open(tester, 'Mafé');
    await tap(tester, find.byType(AmansiBackButton));
    expect(find.byType(DishScreen), findsNothing);
  });

  testWidgets('an option is added with an extra price', (tester) async {
    await open(tester, 'Mafé');
    await tap(tester, find.text('Ajouter une option'));
    await write(tester, 0, 'Suppléments');
    await write(tester, 1, 'Œuf');
    await write(tester, 2, '250');
    await write(tester, 3, 'Fromage');
    await tap(tester, find.text('Plusieurs'));
    await tap(tester, find.byType(AmansiSwitch));
    await tap(tester, find.text('Enregistrer'));

    final saved = app.menu.savedChoices.single;
    expect((saved.id, saved.name, saved.required, saved.minimum, saved.maximum), (null, 'Suppléments', false, 0, 2));
    expect(saved.options.map((option) => option.extraPrice), [cfa(250), cfa(0)]);
    expect(find.byType(ChoiceScreen), findsNothing);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('deleting an option is confirmed', (tester) async {
    await open(tester, 'Yassa');
    expect(find.text('Un choix obligatoire : Riz, Alloco'), findsOneWidget);
    await tap(tester, find.text('Accompagnement'));
    await tap(tester, deleteButton);
    await tap(tester, find.text('Annuler'));
    expect(app.menu.changes, isEmpty);

    await tap(tester, deleteButton);
    await tap(tester, find.text('Supprimer'));
    expect(app.menu.changes, ['removeChoice side']);
    expect(find.byType(ChoiceScreen), findsNothing);
    await letMessageGo(tester);
  }, variant: bothPlatforms);
}
