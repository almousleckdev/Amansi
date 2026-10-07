import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the given glyph and label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AmansiCategoryTile(glyph: Icons.icecream, label: 'Desserts'))),
    );

    expect(find.byIcon(Icons.icecream), findsOneWidget);
    expect(find.text('Desserts'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(glyph: Icons.icecream, label: 'Desserts', onTap: () => tapped = true),
        ),
      ),
    );

    await tester.tap(find.byType(AmansiCategoryTile));

    expect(tapped, isTrue);
  });

  testWidgets('reacts to a tap on iOS too', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          body: AmansiCategoryTile(glyph: Icons.icecream, label: 'Desserts', onTap: () => tapped = true),
        ),
      ),
    );

    await tester.tap(find.byType(AmansiCategoryTile));

    expect(tapped, isTrue);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('keeps a long label on one line', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 60, child: AmansiCategoryTile(glyph: Icons.icecream, label: 'A very long category name')),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('A very long category name'));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('is a 48 point soft rounded square in the primary color', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AmansiCategoryTile(glyph: Icons.icecream, label: 'Desserts'))),
    );

    final tile = tester.widget<Container>(find.byType(Container).first);
    final decoration = tile.decoration as BoxDecoration;
    expect(tile.constraints?.maxWidth, AmansiCategoryTile.tileSize);
    expect(decoration.shape, BoxShape.rectangle);
    expect(tester.widget<Icon>(find.byType(Icon)).color, AmansiColors.primary);
  });

  testWidgets('fits in a paged-grid cell without overflowing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiPagedGrid(
            itemHeight: 100,
            children: [
              for (var i = 0; i < 10; i++) AmansiCategoryTile(glyph: Icons.icecream, label: 'Desserts $i'),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
