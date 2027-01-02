import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'vendor_test_app.dart';

extension OpenRestaurantTile on VendorTestApp {
  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openTile(
    WidgetTester tester,
    String tile, {
    Size size = const Size(800, 2400),
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text(tile));
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
  }
}
