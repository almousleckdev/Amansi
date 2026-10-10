import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(TargetPlatform platform) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(
    body: AmansiConsentCheckbox(value: true, onChanged: (_) {}, label: const TextSpan(text: 'I agree')),
  ),
);

void main() {
  testWidgets('the checked box uses the Amansi green on iOS, not the system blue', (tester) async {
    await tester.pumpWidget(_host(TargetPlatform.iOS));

    final box = tester.widget<CupertinoCheckbox>(find.byType(CupertinoCheckbox));
    expect(box.activeColor, AmansiColors.primary);
  });

  testWidgets('the checked box uses the Amansi green on Android', (tester) async {
    await tester.pumpWidget(_host(TargetPlatform.android));

    final box = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(box.activeColor, AmansiColors.primary);
  });
}
