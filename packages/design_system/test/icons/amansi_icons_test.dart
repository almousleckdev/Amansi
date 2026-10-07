import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('shows the Cupertino icon on iOS', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiIcon(AmansiIcons.search)));

    expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
  });

  testWidgets('shows the Material icon on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiIcon(AmansiIcons.search)));

    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.search), findsNothing);
  });

  test('every icon has two different glyphs, one per platform family', () {
    for (final icon in AmansiIcons.all) {
      expect(icon.material, isNot(icon.cupertino));
    }
  });

  test('no Cupertino glyph is a Material glyph and the other way round', () {
    for (final icon in AmansiIcons.all) {
      expect(icon.cupertino.fontFamily, 'CupertinoIcons');
      expect(icon.material.fontFamily, 'MaterialIcons');
    }
  });

  testWidgets('passes the size and color on', (tester) async {
    await tester.pumpWidget(
      _harness(TargetPlatform.android, const AmansiIcon(AmansiIcons.home, size: 30, color: Colors.red)),
    );

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, 30);
    expect(icon.color, Colors.red);
  });
}
