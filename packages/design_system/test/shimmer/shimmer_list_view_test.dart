import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the requested number of shimmer list tiles', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ShimmerListView(itemCount: 4),
      ),
    );

    expect(find.byType(ShimmerListTile), findsNWidgets(4));
  });
}
