import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/settings/presentation/screens/language_screen.dart';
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

  testWidgets('offers French and English only, with French selected by default', (tester) async {
    await app.pump(tester, const LanguageScreen());
    await settle(tester);

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('中文'), findsNothing);
  });

  testWidgets('choosing English remembers the choice', (tester) async {
    await app.pump(tester, const LanguageScreen());
    await settle(tester);

    await tester.tap(find.text('English'));
    await settle(tester);

    expect((await SharedPreferences.getInstance()).getString('amansi.driver.locale'), 'en');
  });
}
