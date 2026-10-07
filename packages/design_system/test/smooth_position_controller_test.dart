import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the first position is taken as is', (tester) async {
    final controller = SmoothPositionController(vsync: tester);

    controller.moveTo(12.64, -8.0);

    expect(controller.hasPosition, isTrue);
    expect(controller.latitude, 12.64);
    expect(controller.longitude, -8.0);
    controller.dispose();
  });

  testWidgets('a new position is reached gradually and then exactly', (tester) async {
    final controller = SmoothPositionController(vsync: tester);
    controller.moveTo(12.0, -8.0);

    controller.moveTo(13.0, -7.0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(controller.latitude, greaterThan(12.0));
    expect(controller.latitude, lessThan(13.0));

    await tester.pump(const Duration(seconds: 3));
    expect(controller.latitude, closeTo(13.0, 1e-9));
    expect(controller.longitude, closeTo(-7.0, 1e-9));
    controller.dispose();
  });

  testWidgets('an interrupted glide continues from where the marker is', (tester) async {
    final controller = SmoothPositionController(vsync: tester);
    controller.moveTo(12.0, -8.0);
    controller.moveTo(13.0, -8.0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final midway = controller.latitude;

    controller.moveTo(12.0, -8.0);

    expect(controller.latitude, closeTo(midway, 1e-9));
    controller.dispose();
  });

  testWidgets('clearing forgets the position', (tester) async {
    final controller = SmoothPositionController(vsync: tester);
    controller.moveTo(12.0, -8.0);

    controller.clear();

    expect(controller.hasPosition, isFalse);
    controller.dispose();
  });
}
