import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/refreshing_widget.dart';

void main() {
  testWidgets('refreshes at the chosen pace, on return to the app, and stops when closed', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(ProviderScope(child: RefreshingWidget(onRefresh: () => refreshes++)));
    expect(refreshes, 0);

    await tester.pump(const Duration(seconds: 5));
    expect(refreshes, 1);

    for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(refreshes, 2);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
    expect(refreshes, 2);
  });
}
