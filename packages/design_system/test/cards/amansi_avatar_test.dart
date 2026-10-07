import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('shows the platform person icon when there is no photo', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiAvatar(imageUrl: null)));

    expect(find.byIcon(CupertinoIcons.person), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsNothing);
  });

  testWidgets('shows the Material person icon on Android', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiAvatar(imageUrl: null)));

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });

  testWidgets('shows the photo instead of the icon when there is one', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, const AmansiAvatar(imageUrl: 'https://cdn/a.jpg')));

    expect(find.byType(AmansiIcon), findsNothing);
    final box = tester.widget<Container>(find.byType(Container).first).decoration as BoxDecoration;
    expect((box.image!.image as NetworkImage).url, 'https://cdn/a.jpg');
  });

  testWidgets('is a circle of the requested size and is not a Material CircleAvatar', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, const AmansiAvatar(imageUrl: null, size: 40)));

    expect(tester.getSize(find.byType(AmansiAvatar)), const Size(40, 40));
    expect(find.byType(CircleAvatar), findsNothing);
  });
}
