import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/presentation/widgets/restaurant_header.dart';

import '../support/vendor_test_app.dart';

void main() {
  Finder pageTitle(String title) => find.descendant(of: find.byType(AmansiAppBar), matching: find.text(title));

  List<String> tabLabels(WidgetTester tester) =>
      tester.widget<AmansiNavBar>(find.byType(AmansiNavBar)).items.map((item) => item.label).toList();

  Future<void> open(WidgetTester tester) => VendorTestApp(signedIn: true).open(tester);

  testWidgets('the app starts in French on the orders tab', (tester) async {
    await open(tester);

    expect(tabLabels(tester), ['Commandes', 'Menu', 'Messages', 'Restaurant']);
    expect(pageTitle('Chez Awa'), findsOneWidget);
  });

  testWidgets('each tab opens its own page', (tester) async {
    await open(tester);

    for (final (label, page) in [
      ('Menu', pageTitle('Menu')),
      ('Messages', pageTitle('Messages')),
      ('Restaurant', find.byType(RestaurantHeader)),
      ('Commandes', pageTitle('Chez Awa')),
    ]) {
      await tester.tap(find.bySemanticsLabel(label).last);
      await tester.pumpAndSettle();

      expect(page, findsOneWidget);
    }
  });

  testWidgets('the app uses the shared theme', (tester) async {
    await open(tester);

    final theme = Theme.of(tester.element(find.byType(AmansiNavBar)));
    expect(theme.colorScheme.primary, AmansiColors.primary);
    expect(theme.scaffoldBackgroundColor, AmansiColors.surface);
  });

  testWidgets('the page title bar follows the phone', (tester) async {
    await open(tester);

    final isApple = debugDefaultTargetPlatformOverride == TargetPlatform.iOS;
    expect(find.byType(CupertinoNavigationBar), isApple ? findsOneWidget : findsNothing);
    expect(find.byType(AppBar), isApple ? findsNothing : findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
