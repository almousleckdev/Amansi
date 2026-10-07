import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';
import 'package:user_app/features/restaurant/presentation/option_group_rule.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

OptionGroupDto _group({required bool required, required int min, required int max}) => OptionGroupDto(
      id: 'g',
      name: 'Extras',
      required: required,
      minSelections: min,
      maxSelections: max,
      options: [OptionDto(id: 'o', name: 'Egg', priceDelta: xof(0))],
    );

Future<AppLocalizations> _l10n(WidgetTester tester, String locale) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        l10n = AppLocalizations.of(context);
        return const SizedBox();
      }),
    ),
  );
  return l10n;
}

void main() {
  testWidgets('says to choose one when only one option can be picked', (tester) async {
    final l10n = await _l10n(tester, 'en');

    expect(optionGroupRule(l10n, _group(required: true, min: 1, max: 1)), 'Choose 1');
    expect(optionGroupRule(l10n, _group(required: false, min: 0, max: 1)), 'Choose 1');
  });

  testWidgets('says up to N when several can be picked and none is needed', (tester) async {
    final l10n = await _l10n(tester, 'en');

    expect(optionGroupRule(l10n, _group(required: false, min: 0, max: 3)), 'Choose up to 3');
  });

  testWidgets('says exactly N when the minimum equals the maximum', (tester) async {
    final l10n = await _l10n(tester, 'en');

    expect(optionGroupRule(l10n, _group(required: true, min: 2, max: 2)), 'Choose 2');
  });

  testWidgets('says a range when at least some are needed', (tester) async {
    final l10n = await _l10n(tester, 'en');

    expect(optionGroupRule(l10n, _group(required: true, min: 2, max: 4)), 'Choose 2 to 4');
  });

  testWidgets('speaks French for a French customer', (tester) async {
    final l10n = await _l10n(tester, 'fr');

    expect(optionGroupRule(l10n, _group(required: true, min: 1, max: 1)), 'Choisissez 1');
    expect(optionGroupRule(l10n, _group(required: false, min: 0, max: 3)), 'Choisissez jusqu\'à 3');
    expect(optionGroupRule(l10n, _group(required: true, min: 2, max: 4)), 'Choisissez de 2 à 4');
  });
}
