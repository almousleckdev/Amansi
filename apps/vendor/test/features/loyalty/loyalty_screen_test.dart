import '../../support/open_restaurant_tile.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/loyalty/data/loyalty_overview.dart';

import '../../support/test_menu.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  testWidgets('shows the card, its rules and its results', (tester) async {
    await app.openTile(tester, 'Carte de fidélité');

    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch)).value, isTrue);
    expect(find.text('10 visites'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^3\s000 FCFA$')), findsOneWidget);
    expect(find.text('Yassa'), findsOneWidget);
    expect(find.text('Vous payez le plat offert. Il est valable 60 jours.'), findsOneWidget);
    expect(find.text('38'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  }, variant: phones);

  testWidgets('a first card needs its dish before it can be saved', (tester) async {
    app.loyalty.current = const LoyaltyOverview(programme: null, openCards: 0, giftsGiven: 0);
    await app.openTile(tester, 'Carte de fidélité');
    await app.tap(tester, find.text('Enregistrer'));
    expect(app.loyalty.saved, isEmpty);

    await app.tap(tester, find.text('Plat offert'));
    expect(find.textContaining('Bissap'), findsNothing);
    await app.tap(tester, find.textContaining('Mafé'));
    await app.tap(tester, find.text('Visites pour un cadeau'));
    await app.tap(tester, find.text('5 visites'));
    await app.tap(tester, find.text('Enregistrer'));

    expect(app.loyalty.saved.single.toJson(), {
      'active': true,
      'visitsNeeded': 5,
      'minimumMinorUnits': 0,
      'productId': 'mafé',
    });
    expect(find.text('Carte de fidélité enregistrée'), findsOneWidget);
  });

  testWidgets('removing the gift dish first asks for a dish worth as much', (tester) async {
    app.menu
      ..dishes = [testDish('Yassa', price: 2500), testDish('Mafé', price: 2500), testDish('Bissap', price: 500)]
      ..failures['deactivate'] = const ApiException(kind: ApiErrorKind.conflict, code: 'DISH_IS_A_GIFT');
    await app.open(tester);
    await app.tap(tester, find.text('Menu'));
    await app.tap(tester, find.byType(AmansiSwitch).first);
    expect(find.text('Ce plat est votre cadeau de fidélité'), findsOneWidget);

    await app.tap(tester, find.text('Choisir un plat'));
    expect(find.textContaining('Bissap, '), findsNothing);
    app.menu.failures.clear();
    await app.tap(tester, find.textContaining('Yassa, '));

    expect(app.loyalty.replacements, ['mafé yassa']);
    expect(app.menu.changes, contains('deactivate mafé'));
  });

  testWidgets('an employee is told to ask a manager', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'moussa',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderRead, VendorPermission.menuAvailability},
    );
    app.menu.failures['deactivate'] = const ApiException(kind: ApiErrorKind.conflict, code: 'DISH_IS_A_GIFT');
    await app.open(tester);
    await app.tap(tester, find.text('Menu'));
    await app.tap(tester, find.byType(AmansiSwitch).first);

    expect(find.textContaining('Un responsable doit'), findsOneWidget);
    expect(app.loyalty.replacements, isEmpty);
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    await app.openTile(tester, 'Carte de fidélité', size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
