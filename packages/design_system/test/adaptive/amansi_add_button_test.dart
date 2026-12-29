import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, VoidCallback? onPressed) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: AmansiAddButton(onPressed: onPressed))),
    );

void main() {
  testWidgets('renders a Cupertino button with a Cupertino plus on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, () {}));

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('renders a Material icon button with a Material plus on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, () {}));

    expect(find.byType(IconButton), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('calls back when tapped on $platform', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_harness(platform, () => taps++));

      await tester.tap(find.byKey(AmansiAddButton.buttonKey));

      expect(taps, 1);
    });

    testWidgets('does nothing without a callback on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, null));

      await tester.tap(find.byKey(AmansiAddButton.buttonKey), warnIfMissed: false);

      expect(find.byType(AmansiAddButton), findsOneWidget);
    });
  }

  testWidgets('an accent button is yellow with a dark plus, and grey when disabled', (tester) async {
    Future<Color?> background(VoidCallback? onPressed) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: AmansiAddButton(accent: true, onPressed: onPressed))),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(AmansiAddButton), matching: find.byType(DecoratedBox)).first,
      );
      return (box.decoration as BoxDecoration).color;
    }

    expect(await background(() {}), AmansiColors.accent);
    expect(tester.widget<Icon>(find.byIcon(Icons.add)).color, AmansiColors.textPrimary);
    expect(await background(null), AmansiColors.shimmerBase);
  });
}
