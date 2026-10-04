import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, AmansiQuantityStepper stepper) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(body: Center(child: stepper)),
    );

void main() {
  testWidgets('renders Cupertino buttons on iOS', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.iOS,
        AmansiQuantityStepper(quantity: 2, onIncrement: () {}, onDecrement: () {}),
      ),
    );

    expect(find.byType(CupertinoButton), findsNWidgets(2));
    expect(find.byType(IconButton), findsNothing);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('renders Material icon buttons on Android', (tester) async {
    await tester.pumpWidget(
      _harness(
        TargetPlatform.android,
        AmansiQuantityStepper(quantity: 2, onIncrement: () {}, onDecrement: () {}),
      ),
    );

    expect(find.byType(IconButton), findsNWidgets(2));
    expect(find.byType(CupertinoButton), findsNothing);
    expect(find.text('2'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('increment and decrement call back on $platform', (tester) async {
      var increments = 0;
      var decrements = 0;
      await tester.pumpWidget(
        _harness(
          platform,
          AmansiQuantityStepper(
            quantity: 2,
            onIncrement: () => increments++,
            onDecrement: () => decrements++,
          ),
        ),
      );

      await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
      await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey));

      expect(increments, 1);
      expect(decrements, 1);
    });

    testWidgets('a null callback disables the button on $platform', (tester) async {
      var decrements = 0;
      await tester.pumpWidget(
        _harness(
          platform,
          AmansiQuantityStepper(quantity: 1, onIncrement: () {}, onDecrement: null),
        ),
      );

      await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey), warnIfMissed: false);

      expect(decrements, 0);
    });
  }

  testWidgets('a compact stepper is narrower than a regular one', (tester) async {
    Future<double> widthOf(bool compact) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: AmansiQuantityStepper(quantity: 2, compact: compact, onIncrement: () {}, onDecrement: () {})),
          ),
        ),
      );
      return tester.getSize(find.byType(AmansiQuantityStepper)).width;
    }

    final regular = await widthOf(false);
    final compact = await widthOf(true);

    expect(compact, lessThan(regular));
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('a compact stepper still reacts to taps on Android', (tester) async {
    var more = 0;
    var fewer = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: AmansiQuantityStepper(quantity: 2, compact: true, onIncrement: () => more++, onDecrement: () => fewer++)),
        ),
      ),
    );

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey));

    expect([more, fewer], [1, 1]);
  });

  testWidgets('a compact stepper still reacts to taps on iOS', (tester) async {
    var more = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          body: Center(child: AmansiQuantityStepper(quantity: 2, compact: true, onIncrement: () => more++, onDecrement: () {})),
        ),
      ),
    );

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));

    expect(more, 1);
  });
}
