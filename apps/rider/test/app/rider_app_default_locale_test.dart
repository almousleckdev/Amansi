import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/app.dart';
import 'package:rider_app/features/settings/presentation/providers/locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/pending_locale_controller.dart';
import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<Locale?> appLocale(WidgetTester tester, List<Override> extra) async {
    await tester.pumpWidget(ProviderScope(overrides: [...app.overrides, ...extra], child: const RiderApp()));
    await tester.pump();
    return tester.widget<MaterialApp>(find.byType(MaterialApp)).locale;
  }

  testWidgets('the app is in French while the saved language is still loading', (tester) async {
    final locale = await appLocale(tester, [localeProvider.overrideWith(PendingLocaleController.new)]);

    expect(locale, const Locale('fr'));
  });

  testWidgets('a driver who never chose a language gets French', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final locale = await appLocale(tester, [localeProvider.overrideWith(LocaleController.new)]);
    await tester.pump(const Duration(milliseconds: 50));

    expect(locale, const Locale('fr'));
  });

  testWidgets('a driver who chose English keeps English', (tester) async {
    SharedPreferences.setMockInitialValues({'amansi.driver.locale': 'en'});
    await appLocale(tester, [localeProvider.overrideWith(LocaleController.new)]);
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('en'));
  });
}
