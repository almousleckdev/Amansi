import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('faces left only when the rider heads west', () {
    expect(MovingRiderMarker.headsLeft(270), isTrue);
    expect(MovingRiderMarker.headsLeft(90), isFalse);
    expect(MovingRiderMarker.headsLeft(0), isFalse);
    expect(MovingRiderMarker.headsLeft(null), isFalse);
  });

  testWidgets('draws a different picture for each side', (tester) async {
    final bytes = File('../../apps/user/assets/icons/rider_marker.png').readAsBytesSync();

    final marker = (await tester.runAsync(() => MovingRiderMarker.render(ByteData.sublistView(bytes))))!;

    expect(marker.facingLeft, isNot(marker.facingRight));
    expect(marker.pointer, isNotEmpty);
  });
}
