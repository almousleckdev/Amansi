import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets('shows the same Material icon on $platform', (tester) async {
      await tester.pumpWidget(_harness(platform, const AmansiIcon(AmansiIcons.orders)));

      expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
    });
  }

  testWidgets('the rider and recommendation icons are the Android ones on iOS', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.iOS,
        const Row(
          children: [
            AmansiIcon(AmansiIcons.rider),
            AmansiIcon(AmansiIcons.personAdd),
            AmansiIcon(AmansiIcons.storefront),
            AmansiIcon(AmansiIcons.partner),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.two_wheeler_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_add_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    expect(find.byIcon(Icons.handshake_outlined), findsOneWidget);
  });

  test('every icon is a Material glyph, so both platforms look the same', () {
    for (final icon in AmansiIcons.all) {
      expect(icon.icon.fontFamily, 'MaterialIcons');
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
