import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/choose_options_dialog.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_submission.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

void main() {
  final many = [
    for (var group = 0; group < 6; group++)
      OptionGroupDto(
        id: 'group-$group',
        name: 'Accompagnement au choix de la maison numéro $group',
        required: true,
        minSelections: 1,
        maxSelections: 10,
        options: [
          for (var option = 0; option < 12; option++)
            OptionDto(
              id: '$group-$option',
              name: option == 0 ? 'Pommes de terre sautées à l’ail $group' : 'Option $option',
              priceDelta: xof(1500),
            ),
        ],
      ),
  ];

  for (final (size, scale) in [(const Size(320, 480), 1.0), (const Size(320, 568), 1.6), (const Size(640, 320), 1.0)]) {
    testWidgets(
      'many choices scroll inside the dialog on a ${size.width.toInt()}x${size.height.toInt()} phone, text x$scale',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('fr'),
            theme: ThemeData(platform: defaultTargetPlatform),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => ChooseOptionsDialog.show(
                    context,
                    product: buildProduct(optionGroups: many),
                    onSubmit: (_, _) async => const ItemSubmission.failed('Le restaurant est fermé pour le moment.'),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final scrollable = find
            .descendant(of: find.byType(ChooseOptionsDialog), matching: find.byType(Scrollable))
            .first;

        for (var group = 0; group < 6; group++) {
          final option = find.byKey(ValueKey('$group-0'));
          await tester.scrollUntilVisible(option, 80, scrollable: scrollable);
          await tester.ensureVisible(option);
          await tester.pumpAndSettle();
          await tester.tap(option);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byType(AmansiButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Le restaurant est fermé pour le moment.'), findsOneWidget);
        expect(tester.getBottomRight(find.byType(ChooseOptionsDialog)).dy, lessThanOrEqualTo(size.height));
      },
      variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}),
    );
  }
}
