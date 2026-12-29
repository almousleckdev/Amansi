import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('faces the side the rider heads to', () {
    expect(MovingRiderMarker.facesLeft(270, before: false), isTrue);
    expect(MovingRiderMarker.facesLeft(90, before: true), isFalse);
  });

  test('keeps its side while the rider heads almost straight up or down', () {
    for (final bearing in [350.0, 0.0, 10.0, 170.0, 190.0, null]) {
      expect(MovingRiderMarker.facesLeft(bearing, before: true), isTrue, reason: '$bearing');
      expect(MovingRiderMarker.facesLeft(bearing, before: false), isFalse, reason: '$bearing');
    }
  });

  testWidgets('draws a different picture for each side', (tester) async {
    final bytes = File('../../apps/user/assets/icons/rider_marker.png').readAsBytesSync();

    final marker = (await tester.runAsync(() => MovingRiderMarker.render(ByteData.sublistView(bytes))))!;

    expect(marker.facingLeft, isNot(marker.facingRight));
    expect(marker.pointer, isNotEmpty);
  });
}
