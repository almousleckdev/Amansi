import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, AmansiSelectionTile tile) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: tile),
    );

void main() {
  testWidgets('renders a CupertinoListTile with a check on iOS when selected', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.iOS,
        AmansiSelectionTile(title: 'Large', selected: true, multiple: false, onChanged: () {}),
      ),
    );

    expect(find.byType(CupertinoListTile), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    expect(find.byIcon(CupertinoIcons.checkmark_circle_fill), findsOneWidget);
  });

  testWidgets('renders a ListTile with a radio icon on Android when single choice', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        AmansiSelectionTile(title: 'Large', selected: true, multiple: false, onChanged: () {}),
      ),
    );

    expect(find.byType(ListTile), findsOneWidget);
    expect(find.byType(CupertinoListTile), findsNothing);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  testWidgets('uses a square mark for multiple choice on iOS', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.iOS,
        AmansiSelectionTile(title: 'Cheese', selected: false, multiple: true, onChanged: () {}),
      ),
    );

    expect(find.byIcon(CupertinoIcons.square), findsOneWidget);
  });

  testWidgets('uses a checkbox for multiple choice on Android', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        AmansiSelectionTile(title: 'Cheese', selected: true, multiple: true, onChanged: () {}),
      ),
    );

    expect(find.byIcon(Icons.check_box), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('shows the title and the trailing text on $platform', (tester) async {
      await tester.pumpWidget(
        _harness(
          platform,
          AmansiSelectionTile(
            title: 'Large',
            trailingText: '+500 FCFA',
            selected: false,
            multiple: false,
            onChanged: () {},
          ),
        ),
      );

      expect(find.text('Large'), findsOneWidget);
      expect(find.text('+500 FCFA'), findsOneWidget);
    });

    testWidgets('tapping calls onChanged on $platform', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(
          platform,
          AmansiSelectionTile(title: 'Large', selected: false, multiple: false, onChanged: () => taps++),
        ),
      );

      await tester.tap(find.text('Large'));

      expect(taps, 1);
    });

    testWidgets('a null onChanged makes the tile inert on $platform', (tester) async {
      await tester.pumpWidget(
        _harness(
          platform,
          const AmansiSelectionTile(title: 'Large', selected: false, multiple: true, onChanged: null),
        ),
      );

      await tester.tap(find.text('Large'));
      await tester.pump();

      expect(find.byType(AmansiSelectionTile), findsOneWidget);
    });
  }
}
