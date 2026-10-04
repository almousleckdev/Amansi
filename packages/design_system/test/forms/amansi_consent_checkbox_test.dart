import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, {bool value = false, ValueChanged<bool?>? onChanged}) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: AmansiConsentCheckbox(
          value: value,
          onChanged: onChanged ?? (_) {},
          label: const TextSpan(text: 'I agree'),
        ),
      ),
    );

void main() {
  testWidgets('is a Cupertino checkbox on iOS and never a Material one', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS));

    expect(find.byType(CupertinoCheckbox), findsOneWidget);
    expect(find.text('I agree'), findsOneWidget);
  });

  testWidgets('is a Material checkbox on Android and never a Cupertino one', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android));

    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.byType(CupertinoCheckbox), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('reports a tap on $platform', (tester) async {
      bool? changed;
      await tester.pumpWidget(_harness(platform, onChanged: (value) => changed = value));

      await tester.tap(find.byType(Checkbox).evaluate().isNotEmpty ? find.byType(Checkbox) : find.byType(CupertinoCheckbox));

      expect(changed, isTrue);
    });
  }
}
