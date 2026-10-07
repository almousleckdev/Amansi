import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, VoidCallback? onTap) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: AmansiTappable(onTap: onTap, child: const Text('Row')))),
    );

void main() {
  testWidgets('uses Cupertino press feedback on iOS', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_harness(TargetPlatform.iOS, () => taps++));

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);

    await tester.tap(find.text('Row'));

    expect(taps, 1);
  });

  testWidgets('uses an ink ripple on Android', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_harness(TargetPlatform.android, () => taps++));

    expect(find.byType(InkWell), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);

    await tester.tap(find.text('Row'));

    expect(taps, 1);
  });

  testWidgets('keeps the surrounding text style instead of the Cupertino action color', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, () {}));

    final style = DefaultTextStyle.of(tester.element(find.text('Row')));
    final outer = DefaultTextStyle.of(tester.element(find.byType(AmansiTappable)));

    expect(style.style.color, outer.style.color);
  });
}
