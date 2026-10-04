import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: child));

void main() {
  testWidgets('is a Cupertino text field on iOS and never a Material one', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiInput(hintText: 'Name')));

    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('is a Material text field on Android and never a Cupertino one', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiInput(hintText: 'Name')));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CupertinoTextField), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('shows the hint and reports typing on $platform', (tester) async {
      String? typed;
      await tester.pumpWidget(_harness(platform, AmansiInput(hintText: 'Name', onChanged: (value) => typed = value)));

      expect(find.text('Name'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Awa');

      expect(typed, 'Awa');
    });

    testWidgets('shows an error message under the field on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, const AmansiInput(hintText: 'Name', errorText: 'Required')));

      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('shows a prefix and a suffix on $platform', (tester) async {
      await tester.pumpWidget(
        _harness(platform, const AmansiInput(hintText: 'Name', prefix: Text('PRE'), suffix: Text('SUF'))),
      );

      expect(find.text('PRE'), findsOneWidget);
      expect(find.text('SUF'), findsOneWidget);
    });

    testWidgets('stops typing at the maximum length on $platform', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(_harness(platform, AmansiInput(hintText: 'Note', controller: controller, maxLength: 4)));

      await tester.enterText(find.byType(EditableText), 'abcdefgh');

      expect(controller.text, 'abcd');
    });

    testWidgets('hides the typed characters when obscured on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, const AmansiInput(hintText: 'Secret', obscureText: true)));

      expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    });

    testWidgets('opens something instead of the keyboard when read-only and tapped on $platform', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(platform, AmansiInput(hintText: 'Pick', readOnly: true, onTap: () => taps++)),
      );

      await tester.tap(find.byType(EditableText));

      expect(taps, 1);
    });
  }
}
