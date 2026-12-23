import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/item_selection.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_size_quantity_bar.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

Widget _host(Widget child, {TargetPlatform platform = TargetPlatform.android}) => MaterialApp(
  theme: ThemeData(platform: platform),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('with no size group, only the stepper renders', (tester) async {
    final selection = ItemSelection(buildProduct());
    await tester.pumpWidget(
      _host(
        ItemSizeQuantityBar(
          selection: selection,
          onSizeSelected: (_) {},
          onIncrement: () {},
          onDecrement: () {},
          localeName: 'fr_ML',
        ),
      ),
    );

    expect(find.byType(AmansiQuantityStepper), findsOneWidget);
    expect(find.byType(SegmentedButton<String>), findsNothing);
    expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsNothing);
  });

  testWidgets('on Android, a size group renders as a SegmentedButton with each option name and its price delta', (
    tester,
  ) async {
    final group = buildSizeGroup();
    final selection = ItemSelection(buildProduct(optionGroups: [group]));
    await tester.pumpWidget(
      _host(
        ItemSizeQuantityBar(
          sizeGroup: group,
          selection: selection,
          onSizeSelected: (_) {},
          onIncrement: () {},
          onDecrement: () {},
          localeName: 'fr_ML',
        ),
      ),
    );

    expect(find.byType(SegmentedButton<String>), findsOneWidget);
    expect(find.text('Regular'), findsOneWidget);
    expect(find.text('Large'), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);
  });

  testWidgets('on iOS, the same size group renders as a CupertinoSlidingSegmentedControl', (tester) async {
    final group = buildSizeGroup();
    final selection = ItemSelection(buildProduct(optionGroups: [group]));
    await tester.pumpWidget(
      _host(
        ItemSizeQuantityBar(
          sizeGroup: group,
          selection: selection,
          onSizeSelected: (_) {},
          onIncrement: () {},
          onDecrement: () {},
          localeName: 'fr_ML',
        ),
        platform: TargetPlatform.iOS,
      ),
    );

    expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsOneWidget);
    expect(find.byType(SegmentedButton<String>), findsNothing);
  });

  testWidgets('tapping an option calls onSizeSelected with that option', (tester) async {
    final group = buildSizeGroup();
    final selection = ItemSelection(buildProduct(optionGroups: [group]));
    OptionDto? tapped;
    await tester.pumpWidget(
      _host(
        ItemSizeQuantityBar(
          sizeGroup: group,
          selection: selection,
          onSizeSelected: (o) => tapped = o,
          onIncrement: () {},
          onDecrement: () {},
          localeName: 'fr_ML',
        ),
      ),
    );

    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();

    expect(tapped?.id, 'large');
  });

  testWidgets('the stepper buttons call onIncrement and onDecrement', (tester) async {
    final selection = ItemSelection(buildProduct());
    var incremented = false;
    await tester.pumpWidget(
      _host(
        ItemSizeQuantityBar(
          selection: selection,
          onSizeSelected: (_) {},
          onIncrement: () => incremented = true,
          onDecrement: () {},
          localeName: 'fr_ML',
        ),
      ),
    );

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));

    expect(incremented, isTrue);
  });

  testWidgets('with a size group, the segmented control shares one pill-shaped bar with the stepper', (tester) async {
    final group = buildSizeGroup();
    final selection = ItemSelection(buildProduct(optionGroups: [group]));
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: ItemSizeQuantityBar(
            sizeGroup: group,
            selection: selection,
            onSizeSelected: (_) {},
            onIncrement: () {},
            onDecrement: () {},
            localeName: 'fr_ML',
          ),
        ),
      ),
    );

    final barTop = tester.getTopLeft(find.byType(ItemSizeQuantityBar)).dy;
    final segmentedCenter = tester.getCenter(find.byType(SegmentedButton<String>)).dy;
    final stepperCenter = tester.getCenter(find.byType(AmansiQuantityStepper)).dy;
    expect((segmentedCenter - stepperCenter).abs(), lessThan(1));
    expect(segmentedCenter, greaterThan(barTop));

    final segmentedLeft = tester.getTopLeft(find.byType(SegmentedButton<String>)).dx;
    final stepperLeft = tester.getTopLeft(find.byType(AmansiQuantityStepper)).dx;
    expect(stepperLeft, greaterThan(segmentedLeft));
  });

  testWidgets('a 4-option size group does not overflow on a narrow phone, on Android and on iOS', (tester) async {
    final group = OptionGroupDto(
      id: 'size',
      name: 'Size',
      required: true,
      minSelections: 1,
      maxSelections: 1,
      options: [
        OptionDto(id: 'small', name: 'Petite', priceDelta: xof(0)),
        OptionDto(id: 'medium', name: 'Moyenne', priceDelta: xof(500)),
        OptionDto(id: 'large', name: 'Grande', priceDelta: xof(1000)),
        OptionDto(id: 'family', name: 'Très Grande Familiale', priceDelta: xof(2500)),
      ],
    );

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final selection = ItemSelection(buildProduct(optionGroups: [group]));
      await tester.pumpWidget(
        _host(
          Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: ItemSizeQuantityBar(
              sizeGroup: group,
              selection: selection,
              onSizeSelected: (_) {},
              onIncrement: () {},
              onDecrement: () {},
              localeName: 'fr_ML',
            ),
          ),
          platform: platform,
        ),
      );

      expect(tester.takeException(), isNull, reason: 'overflowed on $platform');
    }
  });
}
