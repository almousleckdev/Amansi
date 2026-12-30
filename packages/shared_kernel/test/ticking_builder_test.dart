import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rebuilds with the time of the clock every second', (tester) async {
    var now = DateTime(2026, 12, 29, 12);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [clockProvider.overrideWithValue(() => now)],
        child: TickingBuilder(builder: (_, now) => Text('${now.second}', textDirection: TextDirection.ltr)),
      ),
    );
    expect(find.text('0'), findsOneWidget);

    now = now.add(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('7'), findsOneWidget);
  });
}
