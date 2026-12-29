import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const button = Key('button');

  Future<Rect> bottomButton(WidgetTester tester, TargetPlatform platform, {double keyboard = 0}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = FakeViewPadding(bottom: keyboard > 0 ? 0 : 48);
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: platform),
        builder: (_, child) => AmansiSystemBarInset(child: child!),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(key: button, width: 100, height: 40),
          ),
        ),
      ),
    );
    return tester.getRect(find.byKey(button));
  }

  testWidgets('on Android nothing is drawn under the navigation bar', (tester) async {
    expect((await bottomButton(tester, TargetPlatform.android)).bottom, 752);
  });

  testWidgets('with the keyboard open the content sits right above it', (tester) async {
    expect((await bottomButton(tester, TargetPlatform.android, keyboard: 300)).bottom, 500);
  });

  testWidgets('an iPhone keeps drawing to the edge', (tester) async {
    expect((await bottomButton(tester, TargetPlatform.iOS)).bottom, 800);
  });
}
