import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('the label and title choices never touch on a narrow ${platform.name} at text x$scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: ThemeData(platform: platform),
              locale: const Locale('fr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(size: const Size(320, 900), textScaler: TextScaler.linear(scale)),
                child: const AddressFormScreen(),
              ),
            ),
          ),
        );

        final chips = [
          for (final chip in find.byType(AmansiChip).evaluate()) tester.getRect(find.byWidget(chip.widget)),
        ];
        final title = tester.getRect(find.text('Civilité (facultatif)'));
        for (final (index, chip) in chips.indexed) {
          expect(chip.right, lessThanOrEqualTo(320 - AmansiSpacing.m));
          expect(chip.inflate(AmansiSpacing.xs).overlaps(title), isFalse);
          for (final other in chips.skip(index + 1)) {
            expect(chip.inflate(AmansiSpacing.xs).overlaps(other), isFalse);
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
