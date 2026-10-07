import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/presentation/widgets/home_panel_corner_band.dart';

void main() {
  late ValueNotifier<double> offset;

  setUp(() => offset = ValueNotifier<double>(0));

  tearDown(() => offset.dispose());

  Future<void> pumpBand(WidgetTester tester) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [HomePanelCornerBand(scrollOffset: offset, height: 24)]),
    ),
  );

  double bandHeight(WidgetTester tester) => tester.getSize(find.byType(SizedBox)).height;

  testWidgets('fills the corner height while the list rests at the top', (tester) async {
    await pumpBand(tester);

    expect(bandHeight(tester), 24);
  });

  testWidgets('keeps its full height while the list is pulled down to refresh', (tester) async {
    await pumpBand(tester);

    offset.value = -80;
    await tester.pump();

    expect(bandHeight(tester), 24);
  });

  testWidgets('shrinks as the list scrolls and disappears once the corners are out of view', (tester) async {
    await pumpBand(tester);

    offset.value = 10;
    await tester.pump();
    expect(bandHeight(tester), 14);

    offset.value = 200;
    await tester.pump();
    expect(bandHeight(tester), 0);
  });
}
