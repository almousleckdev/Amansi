import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/providers/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openChoice(WidgetTester tester) async {
    await app.pump(
      tester,
      Consumer(
        builder: (context, ref, _) => Scaffold(
          body: ElevatedButton(
            onPressed: () => pickLanguage(context, onChosen: ref.read(localeProvider.notifier).choose),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await settle(tester);
  }

  testWidgets('offers French and English only, in the same choice sheet as the customer app', (tester) async {
    await openChoice(tester);

    expect(find.text('Français'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('中文'), findsNothing);
  });

  testWidgets('choosing English remembers the choice', (tester) async {
    await openChoice(tester);

    await tester.tap(find.text('English'));
    await settle(tester);

    expect((await SharedPreferences.getInstance()).getString('amansi.driver.locale'), 'en');
  });

  testWidgets('closing the sheet changes nothing', (tester) async {
    await openChoice(tester);

    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    expect((await SharedPreferences.getInstance()).getString('amansi.driver.locale'), isNull);
  });
}
