import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('the icon badge shows the Material glyph on Android and the Cupertino one on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiIconBadge(icon: AmansiIcons.phone)));
    expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.phone), findsNothing);
  });

  testWidgets('the icon badge shows the Cupertino glyph on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiIconBadge(icon: AmansiIcons.phone)));
    expect(find.byIcon(CupertinoIcons.phone), findsOneWidget);
    expect(find.byIcon(Icons.phone_outlined), findsNothing);
  });

  testWidgets('the icon badge is a circle of the requested size', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiIconBadge(icon: AmansiIcons.phone, size: 48)));

    expect(tester.getSize(find.byType(AmansiIconBadge)), const Size(48, 48));
  });

  testWidgets('the detail row shows its label, value and trailing widget', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        const AmansiDetailRow(
          icon: AmansiIcons.place,
          label: 'Address',
          value: 'ACI 2000, Bamako',
          trailing: Text('go'),
        ),
      ),
    );

    expect(find.text('Address'), findsOneWidget);
    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
    expect(find.text('go'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('the detail row reacts to a tap on $platform', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(
          platform,
          AmansiDetailRow(icon: AmansiIcons.phone, label: 'Phone', value: '70 00 00 00', onTap: () => taps++),
        ),
      );

      await tester.tap(find.text('70 00 00 00'));

      expect(taps, 1);
    });
  }

  testWidgets('the section card shows a header with the title, subtitle and trailing widget', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        const AmansiSectionCard(title: 'When', subtitle: 'Pick a day', trailing: Text('Required'), child: Text('body')),
      ),
    );

    expect(find.text('When'), findsOneWidget);
    expect(find.text('Pick a day'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('body'), findsOneWidget);
  });

  testWidgets('the section card without a title has no header', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiSectionCard(child: Text('body'))));

    expect(find.text('body'), findsOneWidget);
    expect(find.byType(Row), findsNothing);
  });
}
