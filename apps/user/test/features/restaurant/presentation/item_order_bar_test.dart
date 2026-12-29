import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/item_selection.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_order_bar.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

void main() {
  var added = 0;
  var more = 0;

  Future<void> pump(WidgetTester tester, ItemSelection selection, {String? error}) {
    added = 0;
    more = 0;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ItemOrderBar(
            selection: selection,
            actionLabel: 'Add · 125,000 FCFA',
            submitting: false,
            errorMessage: error,
            onIncrement: () => more++,
            onDecrement: () {},
            onSubmit: () => added++,
          ),
        ),
      ),
    );
  }

  testWidgets('says which choice is missing and waits for it', (tester) async {
    final group = buildSizeGroup();
    final selection = ItemSelection(buildProduct(optionGroups: [group]));
    await pump(tester, selection);

    expect(find.text('Choose: Size'), findsOneWidget);
    await tester.tap(find.byType(AmansiButton));
    expect(added, 0);

    selection.toggle(group, 'large');
    await pump(tester, selection);
    expect(find.text('Choose: Size'), findsNothing);
    await tester.tap(find.byType(AmansiButton));
    expect(added, 1);
  });

  testWidgets('one is the fewest, and more can be added', (tester) async {
    await pump(tester, ItemSelection(buildProduct()));

    expect(tester.widget<AmansiQuantityStepper>(find.byType(AmansiQuantityStepper)).onDecrement, isNull);
    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    expect(more, 1);
  });

  testWidgets('shows why adding failed', (tester) async {
    await pump(tester, ItemSelection(buildProduct()), error: 'Closed right now');
    expect(find.text('Closed right now'), findsOneWidget);
  });
}
