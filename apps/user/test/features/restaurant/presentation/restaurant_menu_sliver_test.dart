import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_category_rail.dart';
import 'package:user_app/features/restaurant/presentation/widgets/menu_section.dart';
import 'package:user_app/features/restaurant/presentation/widgets/restaurant_menu_sliver.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../support/fakes.dart';

MenuSection _section(String id, String title, {int products = 6}) => MenuSection(
  id: id,
  title: title,
  products: [
    for (var index = 1; index <= products; index++)
      MenuProductDto(
        id: '$id-$index',
        name: '$title dish $index',
        price: xof(1000 * index),
        images: const [],
        optionGroups: const [],
      ),
  ],
);

late ScrollController _page;

Widget _harness(List<MenuSection> sections, ValueChanged<MenuProductDto>? onProductTap) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: CustomScrollView(
      controller: _page,
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
        RestaurantMenuSliver(sections: sections, scrollController: _page, onProductTap: onProductTap),
      ],
    ),
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required List<MenuSection> sections,
  ValueChanged<MenuProductDto>? onProductTap,
}) async {
  _page = ScrollController();
  addTearDown(_page.dispose);
  tester.view.physicalSize = const Size(400, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_harness(sections, onProductTap));
  await tester.pumpAndSettle();
}

Color? _railColorOf(WidgetTester tester, String title) {
  final item = find.ancestor(
    of: find.descendant(of: find.byType(MenuCategoryRail), matching: find.text(title)),
    matching: find.byType(AnimatedContainer),
  );
  return (tester.widget<AnimatedContainer>(item).decoration! as BoxDecoration).color;
}

bool _isSelected(WidgetTester tester, String title) => (_railColorOf(tester, title)?.a ?? 0) > 0;

final _tallSections = [_section('a', 'Burgers'), _section('b', 'Pizza'), _section('c', 'Drinks')];

final _threeSections = [_section('a', 'Burgers'), _section('b', 'Pizza'), _section('c', 'Drinks', products: 2)];

void main() {
  testWidgets('starts on the first category', (tester) async {
    await _pump(tester, sections: _threeSections);

    expect(_isSelected(tester, 'Burgers'), isTrue);
    expect(_isSelected(tester, 'Pizza'), isFalse);
  });

  testWidgets('follows the products as they are scrolled', (tester) async {
    await _pump(tester, sections: _tallSections);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await tester.pumpAndSettle();

    expect(_isSelected(tester, 'Pizza'), isTrue);
    expect(_isSelected(tester, 'Burgers'), isFalse);
  });

  testWidgets('selects the last category once the end is reached even when it is short', (tester) async {
    await _pump(tester, sections: _threeSections);

    await tester.fling(find.byType(CustomScrollView), const Offset(0, -3000), 4000);
    await tester.pumpAndSettle();

    expect(_isSelected(tester, 'Drinks'), isTrue);
  });

  testWidgets('tapping a category scrolls its products to the top and selects it', (tester) async {
    await _pump(tester, sections: _threeSections);
    final viewportTop = tester.getTopLeft(find.byType(CustomScrollView)).dy;

    await tester.tap(find.descendant(of: find.byType(MenuCategoryRail), matching: find.text('Pizza')));
    await tester.pumpAndSettle();

    expect(_isSelected(tester, 'Pizza'), isTrue);
    expect(tester.getTopLeft(find.widgetWithText(Padding, 'Pizza').last).dy - viewportTop, lessThan(60));
    expect(find.text('Pizza dish 1'), findsOneWidget);
  });

  testWidgets('has no rail when there is a single category', (tester) async {
    await _pump(tester, sections: [_section('a', 'Burgers')]);

    expect(find.byType(MenuCategoryRail), findsNothing);
    expect(find.text('Burgers dish 1'), findsOneWidget);
  });

  testWidgets('says the menu is empty when there is nothing to show', (tester) async {
    await _pump(tester, sections: const []);

    final l10n = AppLocalizations.of(tester.element(find.byType(RestaurantMenuSliver)));
    expect(find.text(l10n.menuEmptyMessage), findsOneWidget);
  });

  testWidgets('tapping a product or its add button reports that product', (tester) async {
    final tapped = <String>[];
    await _pump(tester, sections: _threeSections, onProductTap: (product) => tapped.add(product.id));

    await tester.tap(find.text('Burgers dish 1'));
    await tester.tap(find.byKey(AmansiAddButton.buttonKey).first);

    expect(tapped, ['a-1', 'a-1']);
  });

  testWidgets('a restaurant that cannot take orders shows the products dimmed and ignores taps', (tester) async {
    await _pump(tester, sections: _threeSections);

    final tile = find.ancestor(of: find.text('Burgers dish 1'), matching: find.byType(Opacity)).first;
    expect(tester.widget<Opacity>(tile).opacity, 0.5);
    expect(tester.widget<AmansiAddButton>(find.byType(AmansiAddButton).first).onPressed, isNull);
  });

  testWidgets('fits a narrow phone with long category and dish names without overflowing', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sections = [
      MenuSection(
        id: 'a',
        title: 'Plats traditionnels maliens du midi',
        products: [
          MenuProductDto(
            id: 'a-1',
            name: 'Poulet braisé accompagné de riz gras et de légumes de saison',
            description: 'Une très longue description qui doit rester sur deux lignes au maximum sans jamais déborder.',
            price: xof(12500),
            images: const [],
            optionGroups: const [],
          ),
        ],
      ),
      _section('b', 'Boissons fraîches et jus naturels'),
    ];
    _page = ScrollController();
    addTearDown(_page.dispose);
    await tester.pumpWidget(_harness(sections, (_) {}));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Poulet braisé'), findsOneWidget);
  });

  testWidgets('the rail stays pinned beside the products while the page scrolls', (tester) async {
    await _pump(tester, sections: _threeSections);
    final railTop = tester.getTopLeft(find.byType(MenuCategoryRail)).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(MenuCategoryRail), matching: find.text('Burgers')), findsOneWidget);
    expect(tester.getTopLeft(find.byType(MenuCategoryRail)).dy, lessThanOrEqualTo(railTop));
    expect(tester.getTopLeft(find.byType(MenuCategoryRail)).dy, lessThan(40));
  });

  testWidgets('the menu is white and light: a plain rail and a small outlined add button', (tester) async {
    await _pump(tester, sections: _threeSections, onProductTap: (_) {});

    final rail = tester.widget<ColoredBox>(
      find.descendant(of: find.byType(MenuCategoryRail), matching: find.byType(ColoredBox)).first,
    );
    expect(rail.color, AmansiColors.surface);
    final add = tester.widget<AmansiAddButton>(find.byType(AmansiAddButton).first);
    expect(add.diameter, lessThanOrEqualTo(28));
    expect(add.outlined, isTrue);
    expect(tester.getSize(find.byType(AmansiAddButton).first).width, lessThanOrEqualTo(28));
  });

  testWidgets('tapping the last category lands on it and keeps the rail in view', (tester) async {
    await _pump(tester, sections: _threeSections);

    await tester.tap(find.descendant(of: find.byType(MenuCategoryRail), matching: find.text('Drinks')));
    await tester.pumpAndSettle();

    expect(_isSelected(tester, 'Drinks'), isTrue);
    expect(find.byType(MenuCategoryRail), findsOneWidget);
    expect(tester.getTopLeft(find.byType(MenuCategoryRail)).dy, lessThan(40));
    expect(find.text('Drinks dish 1'), findsOneWidget);
  });
}
