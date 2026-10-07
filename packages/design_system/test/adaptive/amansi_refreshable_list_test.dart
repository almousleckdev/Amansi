import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Future<void> Function() onRefresh) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: AmansiRefreshableList(
          onRefresh: onRefresh,
          padding: const EdgeInsets.all(8),
          children: const [Text('One'), Text('Two')],
        ),
      ),
    );

void main() {
  testWidgets('uses the Cupertino refresh control on iOS and never a Material indicator', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.iOS, () async {}));

    expect(find.byType(CupertinoSliverRefreshControl, skipOffstage: false), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsNothing);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('uses the Material refresh indicator on Android and never a Cupertino control', (tester) async {
    await tester.pumpWidget(_harness(TargetPlatform.android, () async {}));

    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.byType(CupertinoSliverRefreshControl), findsNothing);
    expect(find.text('One'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('pulling down refreshes on $platform', (tester) async {
      var refreshes = 0;
      await tester.pumpWidget(
        _harness(platform, () async {
          refreshes++;
        }),
      );

      await tester.fling(find.text('One'), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(refreshes, 1);
    });
  }
}
