import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/menu/presentation/screens/dish_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Menu'));
  }

  testWidgets('the first section is shown and the column opens another one', (tester) async {
    await openMenu(tester);
    expect(find.text('Yassa'), findsOneWidget);
    expect(find.text('1 option'), findsOneWidget);
    expect(find.text('Bissap'), findsNothing);

    await tap(tester, find.text('Boissons'));
    expect(find.text('Bissap'), findsOneWidget);
    expect(find.text('Épuisé'), findsOneWidget);
    expect(find.text('Yassa'), findsNothing);
  }, variant: bothPlatforms);

  testWidgets('one tap marks a dish sold out and updates the counts', (tester) async {
    await openMenu(tester);
    await tap(tester, find.byType(AmansiSwitch).last);

    expect(app.menu.changes, ['deactivate yassa']);
    expect(find.text('Épuisés 2'), findsOneWidget);
    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch).last).value, isFalse);
  }, variant: bothPlatforms);

  testWidgets('a refused change puts the switch back and says why', (tester) async {
    app.menu.failures['deactivate'] = const ApiException(kind: ApiErrorKind.network);
    await openMenu(tester);
    await tap(tester, find.byType(AmansiSwitch).last);

    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch).last).value, isTrue);
    expect(find.text('Épuisés 1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('an older refresh never undoes a change', (tester) async {
    await openMenu(tester);
    final gate = app.menu.fetchGate = Completer<void>();
    await tap(tester, find.text('Commandes'));
    await tap(tester, find.text('Menu').last);
    await tap(tester, find.byType(AmansiSwitch).last);
    gate.complete();
    await tester.pumpAndSettle();

    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch).last).value, isFalse);
  });

  testWidgets('filters and searches the dishes', (tester) async {
    await openMenu(tester);
    await tap(tester, find.text('Épuisés 1'));
    expect(find.text('Bissap'), findsOneWidget);
    expect(find.text('Yassa'), findsNothing);

    await tap(tester, find.text('Tous 3'));
    await tap(tester, find.byTooltip('Rechercher un plat'));
    await tester.enterText(find.byType(EditableText), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun plat trouvé'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'maf');
    await tester.pumpAndSettle();
    expect(find.text('Mafé'), findsOneWidget);
  });

  testWidgets('staff can only mark a dish sold out', (tester) async {
    app.account.account = const VendorAccount(
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderUpdate, VendorPermission.menuAvailability},
    );
    await openMenu(tester);
    expect(find.text('Ajouter'), findsNothing);
    await tap(tester, find.text('Yassa'));
    expect(find.byType(DishScreen), findsNothing);

    await tap(tester, find.byType(AmansiSwitch).last);
    expect(app.menu.changes, ['deactivate yassa']);
  }, variant: bothPlatforms);

  testWidgets('without the permission the switch does not answer', (tester) async {
    app.account.account = const VendorAccount(businessName: 'Chez Awa', status: BusinessStatus.active);
    await openMenu(tester);

    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch).last).onChanged, isNull);
  });

  testWidgets('an empty menu invites the owner to add a dish', (tester) async {
    app.menu
      ..dishes = []
      ..sections = [];
    await openMenu(tester);
    expect(find.text('Votre menu est vide'), findsOneWidget);

    await tap(tester, find.text('Ajouter'));
    expect(find.text('Nouveau plat'), findsOneWidget);
  });
}
