import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_body.dart';
import 'package:user_app/features/restaurant/presentation/widgets/more_from_vendor_row.dart';
import 'package:user_app/features/restaurant/presentation/widgets/option_group_chips.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_submission.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('shows the vendor name badge but no rating badge when there is no rating yet', (tester) async {
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(),
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
          vendorName: 'Chez Fatou',
          vendorRating: null,
        ),
      ),
    );
    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.textContaining('★'), findsNothing);
  });

  testWidgets('shows a rating badge with the average and count when a rating exists', (tester) async {
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(),
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
          vendorName: 'Chez Fatou',
          vendorRating: const RatingSummaryDto(average: 4.6, count: 328),
        ),
      ),
    );
    expect(find.textContaining('4.6'), findsOneWidget);
    expect(find.textContaining('328'), findsOneWidget);
  });

  testWidgets('every option group is shown as chips, whatever its rule', (tester) async {
    final toppings = OptionGroupDto(
      id: 'toppings',
      name: 'Toppings',
      required: false,
      minSelections: 0,
      maxSelections: 1,
      options: [OptionDto(id: 'cheese', name: 'Cheese', priceDelta: xof(100))],
    );
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(optionGroups: [buildSizeGroup(), toppings]),
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
        ),
      ),
    );
    expect(find.byType(OptionGroupChips), findsNWidgets(2));
    expect(find.text('Toppings'), findsOneWidget);
  });

  testWidgets('otherProducts render in the more-from-vendor row', (tester) async {
    final current = buildProduct(id: 'p-1', name: 'Cheeseburger');
    final sibling = buildProduct(id: 'p-2', name: 'Fries');
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: current,
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
          otherProducts: [sibling],
        ),
      ),
    );
    expect(find.byType(MoreFromVendorRow), findsOneWidget);
    expect(find.text('Fries'), findsOneWidget);
  });

  testWidgets('a long vendor name next to a rating badge does not overflow the badge row', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(),
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
          vendorName: 'Restaurant Le Grand Maquis de Bamako-Coura',
          vendorRating: const RatingSummaryDto(average: 4.6, count: 328),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('the add button stays in view however long the page is', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final toppings = OptionGroupDto(
      id: 'toppings',
      name: 'Toppings',
      required: false,
      minSelections: 0,
      maxSelections: 3,
      options: [for (var i = 0; i < 20; i++) OptionDto(id: '$i', name: 'Topping $i', priceDelta: xof(100))],
    );
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(optionGroups: [toppings]),
          actionLabel: (l10n, total) => 'Add',
          onSubmit: (_, _) async => const ItemSubmission.added(),
          fillsPage: true,
        ),
      ),
    );

    expect(tester.getBottomLeft(find.text('Add')).dy, lessThan(640));
  });

  testWidgets('the page is plain: no section sits in a card', (tester) async {
    await tester.pumpWidget(
      _host(
        ItemSheetBody(
          product: buildProduct(optionGroups: [buildSizeGroup()]),
          actionLabel: (l10n, total) => total,
          onSubmit: (_, _) async => const ItemSubmission.added(),
          otherProducts: [buildProduct()],
        ),
      ),
    );

    expect(find.byType(OptionGroupChips), findsOneWidget);
    expect(find.byType(MoreFromVendorRow), findsOneWidget);
    expect(find.byType(AmansiSectionCard), findsNothing);
  });
}
