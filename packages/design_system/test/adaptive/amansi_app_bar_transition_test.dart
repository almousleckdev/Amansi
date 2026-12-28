import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('going back never shows the title of a hidden tab on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Builder(
          builder: (context) => Scaffold(
            body: IndexedStack(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        appBar: AmansiAppBar(title: 'Messages'),
                        body: SizedBox(),
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
                const Scaffold(
                  appBar: AmansiAppBar(title: 'Orders'),
                  body: SizedBox(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AmansiBackButton));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('Orders').hitTestable(), findsNothing);
      expect(find.text('Orders'), findsNothing);
    }
  });
}
