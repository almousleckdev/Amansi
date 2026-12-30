import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late List<Locale> chosen;

  setUp(() => chosen = []);

  Future<void> open(WidgetTester tester) async {
    await pumpSignIn(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => pickLanguage(context, onChosen: (locale) async => chosen.add(locale)),
          child: const Text('go'),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers both languages and hands over the choice', (tester) async {
    await open(tester);
    expect(find.text('Français'), findsOneWidget);
    expect(
      find.byType(CupertinoActionSheet),
      debugDefaultTargetPlatformOverride == TargetPlatform.iOS ? findsOneWidget : findsNothing,
    );
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(chosen, [const Locale('en')]);
  }, variant: bothPlatforms);

  testWidgets('closing the sheet changes nothing', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(chosen, isEmpty);
  });
}
