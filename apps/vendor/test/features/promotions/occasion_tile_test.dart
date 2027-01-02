import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/two_columns.dart';
import 'package:vendor_app/features/promotions/presentation/widgets/occasion_tile.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  testWidgets('two tiles side by side have the same size whatever their words', (tester) async {
    OccasionTile tile(String title, String hint) =>
        OccasionTile(icon: AmansiIcons.table, title: title, hint: hint, selected: false, onTap: () {});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TwoColumns(
            children: [tile('Fête', 'Court'), tile('Nouveau restaurant', 'Un texte bien plus long ici')],
          ),
        ),
      ),
    );

    Size boxOf(String title) =>
        tester.getSize(find.ancestor(of: find.text(title), matching: find.byType(DecoratedBox)).first);
    expect(boxOf('Fête'), boxOf('Nouveau restaurant'));
  }, variant: phones);
}
