import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('draws the Material icon in a colored circle on Android', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        AmansiCircleButton(
          circleKey: const Key('circle'),
          icon: AmansiIcons.share,
          backgroundColor: Colors.black,
          iconColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );

    final circle = tester.widget<DecoratedBox>(find.byKey(const Key('circle')));
    final decoration = circle.decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, Colors.black);
    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.share), findsNothing);
    expect(find.byType(IconButton), findsOneWidget);
    expect(tester.widget<Icon>(find.byType(Icon)).color, Colors.white);
  });

  testWidgets('draws the Cupertino icon in a colored circle on iOS', (tester) async {
    await tester.pumpWidget(
      _harness(TargetPlatform.iOS, AmansiCircleButton(icon: AmansiIcons.share, onPressed: () {})),
    );

    expect(find.byIcon(CupertinoIcons.share), findsOneWidget);
    expect(find.byIcon(Icons.share_outlined), findsNothing);
    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(TargetPlatform.android, AmansiCircleButton(icon: AmansiIcons.chat, onPressed: () => taps++)),
    );

    await tester.tap(find.byType(IconButton));

    expect(taps, 1);
  });
}
