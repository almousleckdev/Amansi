import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_badge.dart';

void main() {
  testWidgets('shows only the label when there is no icon or image', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ItemSheetBadge(label: 'Chez Fatou'))),
    );

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.byType(AmansiIcon), findsNothing);
  });

  testWidgets('shows a leading icon in front of the label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ItemSheetBadge(label: '4.8 (14 289)', icon: AmansiIcons.star))),
    );

    expect(find.text('4.8 (14 289)'), findsOneWidget);
    expect(find.byType(AmansiIcon), findsOneWidget);
  });

  testWidgets('shows a leading avatar image in front of the label instead of an icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ItemSheetBadge(label: 'Pizza Hut', imageUrl: 'https://img.test/logo.png')),
      ),
    );

    expect(find.text('Pizza Hut'), findsOneWidget);
    expect(find.byType(ClipOval), findsOneWidget);
    expect(find.byType(AmansiIcon), findsNothing);
  });
}
