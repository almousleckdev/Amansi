# Customer Storefront Visual Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the customer app's product-detail sheet and menu list in `apps/user` to match an
approved visual direction, using only existing Amansi tokens and only real data, without changing
the cart API, option-selection rules, or navigation structure.

**Architecture:** Two existing widgets (`ItemSheetBody`, `MenuProductTile`'s container) are
restyled or replaced in place; one shared design-system widget (`AmansiImageGallery`) gains an
opt-in mode; two small new composite widgets are added. No DTO, provider, or backend change.

**Tech Stack:** Flutter, Riverpod, the `amansi_design_system` package, existing `flutter_test` /
`amansi_design_system`'s adaptive test conventions.

**Spec:** `docs/superpowers/specs/2026-12-21-customer-storefront-visual-redesign-design.md`

## Global Constraints

- Colors only from `AmansiColors` (`primary #1B3B36`, `primarySoft #3B6B62`, `accent #FACC15`,
  `accentDeep #F59E0B`, `surface`, `surfaceMuted`, `textPrimary`, `textMuted`). No new hex values.
- Spacing only from `AmansiSpacing` (4 / 8 / 16 / 24 / 32). Button radius stays 12 (existing
  `AmansiTheme` shape).
- No fabricated data: no per-product rating, no per-product discount/original price, no ETA badge,
  no favorite heart. A rating badge renders only when `StorefrontLocationDto.rating` is non-null.
- "On iOS every control is Cupertino and on Android every control is Material, with no
  exceptions" (carried over from `2026-10-03-customer-restaurant-menu-design.md`) — this applies
  to the new segmented size control exactly as it does to existing adaptive primitives.
- One type, one file, no exceptions. No comments in source.
- No change to `MenuProductDto`, `OptionGroupDto`, `ItemSelection`'s validity rules, the cart
  payload, or any backend code.
- `MenuProductTile` and `dish_picker_sheet.dart` (booking) are not touched.

## Review Focus

- A size-eligible option group whose options carry a price delta (e.g. Large = +500 FCFA) must
  still show that delta somewhere in the merged bar — not silently dropped.
- A product with zero option groups must still render the merged bar (quantity only) without
  throwing or showing an empty segmented control.
- A product whose only option group is *not* size-eligible (multi-select, or single-choice with
  more than 4 options) must still be fully selectable through the existing `OptionGroupCard` path,
  unchanged.
- `location.rating == null` (a restaurant nobody has reviewed yet) must hide the rating badge
  entirely — never a fake "0.0 (0)".
- A restaurant whose menu has no other product than the one being viewed must render
  `MoreFromVendorRow` as nothing — no empty heading, no broken horizontal list.

---

## Task 1: `AmansiImageGallery` peek mode

**Files:**
- Modify: `packages/design_system/lib/src/cards/amansi_image_gallery.dart`
- Test: `packages/design_system/test/cards/amansi_image_gallery_test.dart`

**Interfaces:**
- Produces: `AmansiImageGallery({..., this.peek = false})`; public constant
  `AmansiImageGallery.peekViewportFraction` (a `double` between 0 and 1, e.g. `0.86`); when
  `peek` is `true` the internal `PageController` is built with
  `viewportFraction: peekViewportFraction`; when `false` (default, current behavior for every
  existing caller) it stays `1.0`.

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('peek mode narrows the viewport so neighbor pages show', (tester) async {
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: AmansiImageGallery(urls: _urls(3), height: 200, peek: true))),
  );
  final pageView = tester.widget<PageView>(find.byKey(AmansiImageGallery.pageViewKey));
  expect(pageView.controller!.viewportFraction, AmansiImageGallery.peekViewportFraction);
});

testWidgets('peek defaults to off, unchanged for every existing caller', (tester) async {
  await _pump(tester, _urls(3));
  final pageView = tester.widget<PageView>(find.byKey(AmansiImageGallery.pageViewKey));
  expect(pageView.controller!.viewportFraction, 1.0);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd packages/design_system && flutter test test/cards/amansi_image_gallery_test.dart`
Expected: FAIL — `peek` parameter and `peekViewportFraction` do not exist.

- [ ] **Step 3: Implement the `peek` parameter**

Add `this.peek = false` to the constructor and `static const peekViewportFraction = 0.86;`. Build
the `PageController` with `viewportFraction: widget.peek ? peekViewportFraction : 1.0`. One line
of judgment left to the implementer: whether neighbor pages additionally need a faded/scaled
look via an `AnimatedBuilder` listening to the controller, or whether the narrower viewport alone
(showing raw image edges) is enough for this pass — either is acceptable; the test only pins the
`viewportFraction` value.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd packages/design_system && flutter test test/cards/amansi_image_gallery_test.dart`
Expected: PASS, and every pre-existing test in that file still passes unmodified.

- [ ] **Step 5: Commit**

```bash
git add packages/design_system/lib/src/cards/amansi_image_gallery.dart packages/design_system/test/cards/amansi_image_gallery_test.dart
git commit -m "feat(design-system): add opt-in peek mode to AmansiImageGallery"
```

---

## Task 2: `ItemSheetHeroGallery` opts into peek

**Files:**
- Modify: `apps/user/lib/features/restaurant/presentation/widgets/item_sheet_hero_gallery.dart`
- Test: Create `apps/user/test/features/restaurant/presentation/item_sheet_hero_gallery_test.dart`

**Interfaces:**
- Consumes: `AmansiImageGallery({..., peek})` from Task 1.

- [ ] **Step 1: Write the failing test**

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_hero_gallery.dart';

void main() {
  testWidgets('the hero gallery opts into the peek carousel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemSheetHeroGallery(urls: const ['https://img.test/1.png', 'https://img.test/2.png']),
        ),
      ),
    );

    final gallery = tester.widget<AmansiImageGallery>(find.byType(AmansiImageGallery));
    expect(gallery.peek, isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_sheet_hero_gallery_test.dart`
Expected: FAIL — `peek` defaults to `false`.

- [ ] **Step 3: Pass `peek: true`**

In `ItemSheetHeroGallery.build`, change `AmansiImageGallery(urls: urls, height: height, borderRadius: 0)`
to add `peek: true`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_sheet_hero_gallery_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/item_sheet_hero_gallery.dart apps/user/test/features/restaurant/presentation/item_sheet_hero_gallery_test.dart
git commit -m "feat(user-app): hero gallery uses the peek carousel"
```

---

## Task 3: `ItemSelection.mergedSizeGroup` and `remainingOptionGroups`

**Files:**
- Modify: `apps/user/lib/features/restaurant/application/item_selection.dart`
- Test: Modify `apps/user/test/features/restaurant/application/item_selection_test.dart`

**Interfaces:**
- Produces: `OptionGroupDto? get mergedSizeGroup` — the first group in `product.optionGroups`
  where `group.required && group.isSingleChoice && group.options.length <= 4`; `null` if none
  qualify. `List<OptionGroupDto> get remainingOptionGroups` — `product.optionGroups` minus
  whichever group `mergedSizeGroup` returned (compare by `id`), in original order.

- [ ] **Step 1: Write the failing tests**

```dart
test('a required single-choice group with 4 or fewer options is the merged size group', () {
  final selection = ItemSelection(_product([size]));
  expect(selection.mergedSizeGroup, size);
  expect(selection.remainingOptionGroups, isEmpty);
});

test('a required single-choice group with more than 4 options is not merged', () {
  final manyOptions = _group(
    'variant', required: true, min: 1, max: 1,
    options: [for (var i = 0; i < 5; i++) _option('opt-$i', 0)],
  );
  final selection = ItemSelection(_product([manyOptions]));
  expect(selection.mergedSizeGroup, isNull);
  expect(selection.remainingOptionGroups, [manyOptions]);
});

test('a multi-select group is not merged even if required', () {
  final multi = _group('toppings', required: true, min: 1, max: 3, options: [_option('cheese', 100)]);
  final selection = ItemSelection(_product([multi]));
  expect(selection.mergedSizeGroup, isNull);
  expect(selection.remainingOptionGroups, [multi]);
});

test('an optional single-choice group is not merged', () {
  final optionalSize = _group('size', required: false, min: 0, max: 1, options: [_option('s', 0)]);
  final selection = ItemSelection(_product([optionalSize]));
  expect(selection.mergedSizeGroup, isNull);
  expect(selection.remainingOptionGroups, [optionalSize]);
});

test('only the first eligible group is merged; a second stays in remainingOptionGroups', () {
  final size = _group('size', required: true, min: 1, max: 1, options: [_option('s', 0), _option('m', 0)]);
  final spice = _group('spice', required: true, min: 1, max: 1, options: [_option('mild', 0), _option('hot', 0)]);
  final selection = ItemSelection(_product([size, spice]));
  expect(selection.mergedSizeGroup, size);
  expect(selection.remainingOptionGroups, [spice]);
});

test('a product with no option groups has no merged group and nothing remaining', () {
  final selection = ItemSelection(_product(const []));
  expect(selection.mergedSizeGroup, isNull);
  expect(selection.remainingOptionGroups, isEmpty);
});
```

(`size` is the existing `final size = _group('size', required: true, min: 1, max: 1, options: [_option('regular', 0), _option('large', 500)]);` already declared at the top of this test file.)

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/application/item_selection_test.dart`
Expected: FAIL — `mergedSizeGroup` and `remainingOptionGroups` do not exist.

- [ ] **Step 3: Implement both getters in `item_selection.dart`**

```dart
OptionGroupDto? get mergedSizeGroup { ... }
List<OptionGroupDto> get remainingOptionGroups { ... }
```

A plain loop or `firstWhere`/`where` from `dart:core` is enough; no new dependency needed.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/application/item_selection_test.dart`
Expected: PASS, all pre-existing tests in the file still pass.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/restaurant/application/item_selection.dart apps/user/test/features/restaurant/application/item_selection_test.dart
git commit -m "feat(user-app): ItemSelection identifies the mergeable size-like option group"
```

---

## Task 4: `ItemSizeQuantityBar` (adaptive merged pill)

**Files:**
- Create: `apps/user/lib/features/restaurant/presentation/widgets/item_size_quantity_bar.dart`
- Test: Create `apps/user/test/features/restaurant/presentation/item_size_quantity_bar_test.dart`

**Interfaces:**
- Consumes: `OptionGroupDto?` and `OptionDto` (existing), `ItemSelection.isSelected(String)`
  (existing), `AmansiQuantityStepper({quantity, onIncrement, onDecrement, compact})` (existing),
  `isCupertinoPlatform(BuildContext)` (existing, from `amansi_design_system`).
- Produces:
  ```dart
  class ItemSizeQuantityBar extends StatelessWidget {
    const ItemSizeQuantityBar({
      super.key,
      this.sizeGroup,
      required this.selection,
      required this.onSizeSelected,
      required this.onIncrement,
      required this.onDecrement,
      required this.localeName,
    });

    final OptionGroupDto? sizeGroup;
    final ItemSelection selection;
    final void Function(OptionDto option)? onSizeSelected;
    final VoidCallback? onIncrement;
    final VoidCallback? onDecrement;
    final String localeName;
  }
  ```
  Later tasks use this exact constructor; `ItemSheetBody` (Task 6) is the only caller.

- [ ] **Step 1: Write the failing tests**

```dart
Widget _host(Widget child, {TargetPlatform platform = TargetPlatform.android}) =>
    MaterialApp(theme: ThemeData(platform: platform), home: Scaffold(body: child));

testWidgets('with no size group, only the stepper renders', (tester) async {
  final selection = ItemSelection(buildProduct());
  await tester.pumpWidget(_host(ItemSizeQuantityBar(
    selection: selection, onSizeSelected: (_) {}, onIncrement: () {}, onDecrement: () {}, localeName: 'fr_ML',
  )));
  expect(find.byType(AmansiQuantityStepper), findsOneWidget);
  expect(find.byType(SegmentedButton<String>), findsNothing);
  expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsNothing);
});

testWidgets('on Android, a size group renders as a SegmentedButton with each option name and its price delta', (tester) async {
  final group = buildSizeGroup(); // Regular (+0), Large (+500)
  final selection = ItemSelection(buildProduct(optionGroups: [group]));
  await tester.pumpWidget(_host(ItemSizeQuantityBar(
    sizeGroup: group, selection: selection, onSizeSelected: (_) {}, onIncrement: () {}, onDecrement: () {}, localeName: 'fr_ML',
  )));
  expect(find.byType(SegmentedButton<String>), findsOneWidget);
  expect(find.text('Regular'), findsOneWidget);
  expect(find.text('Large'), findsOneWidget);
  expect(find.textContaining('500'), findsOneWidget);
});

testWidgets('on iOS, the same size group renders as a CupertinoSlidingSegmentedControl', (tester) async {
  final group = buildSizeGroup();
  final selection = ItemSelection(buildProduct(optionGroups: [group]));
  await tester.pumpWidget(_host(
    ItemSizeQuantityBar(
      sizeGroup: group, selection: selection, onSizeSelected: (_) {}, onIncrement: () {}, onDecrement: () {}, localeName: 'fr_ML',
    ),
    platform: TargetPlatform.iOS,
  ));
  expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsOneWidget);
  expect(find.byType(SegmentedButton<String>), findsNothing);
});

testWidgets('tapping an option calls onSizeSelected with that option', (tester) async {
  final group = buildSizeGroup();
  final selection = ItemSelection(buildProduct(optionGroups: [group]));
  OptionDto? tapped;
  await tester.pumpWidget(_host(ItemSizeQuantityBar(
    sizeGroup: group, selection: selection, onSizeSelected: (o) => tapped = o, onIncrement: () {}, onDecrement: () {}, localeName: 'fr_ML',
  )));
  await tester.tap(find.text('Large'));
  await tester.pumpAndSettle();
  expect(tapped?.id, 'large');
});

testWidgets('the stepper buttons call onIncrement and onDecrement', (tester) async {
  final selection = ItemSelection(buildProduct());
  var incremented = false;
  await tester.pumpWidget(_host(ItemSizeQuantityBar(
    selection: selection, onSizeSelected: (_) {}, onIncrement: () => incremented = true, onDecrement: () {}, localeName: 'fr_ML',
  )));
  await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
  expect(incremented, isTrue);
});
```

(Reuses `buildProduct`/`buildSizeGroup` from `apps/user/test/features/restaurant/support/fakes.dart`.)

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_size_quantity_bar_test.dart`
Expected: FAIL — file does not exist yet.

- [ ] **Step 3: Implement `ItemSizeQuantityBar`**

A `Container` styled as a single rounded pill (`AmansiColors.surfaceMuted` background, radius ~24,
`AmansiSpacing` padding) holding a `Row`: when `sizeGroup != null`, an `Expanded` branch —
`isCupertinoPlatform(context) ? CupertinoSlidingSegmentedControl<String>(...) : SegmentedButton<String>(...)`
— each segment/button labelled with a small private `_SegmentLabel` widget (name, plus a smaller
caption from `AppLocalizations.of(context).priceDeltaLabel(option.priceDelta.format(localeName))`
when `option.priceDelta.amountMinorUnits > 0`, mirroring `OptionGroupCard`'s existing price-delta
text exactly); a thin divider when `sizeGroup != null`; then
`AmansiQuantityStepper(compact: true, quantity: selection.quantity, onIncrement: onIncrement, onDecrement: onDecrement)`.
The selected segment's value is whichever of `sizeGroup!.options` has `selection.isSelected(id)`
true, or none.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_size_quantity_bar_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/item_size_quantity_bar.dart apps/user/test/features/restaurant/presentation/item_size_quantity_bar_test.dart
git commit -m "feat(user-app): add the adaptive merged size/quantity bar"
```

---

## Task 5: `MoreFromVendorRow`

**Files:**
- Create: `apps/user/lib/features/restaurant/presentation/widgets/more_from_vendor_row.dart`
- Test: Create `apps/user/test/features/restaurant/presentation/more_from_vendor_row_test.dart`

**Interfaces:**
- Consumes: `MenuProductDto` (existing, `.name`, `.price.format(localeName)`, `.firstImageUrl`),
  `AmansiImageTile` (existing).
- Produces:
  ```dart
  class MoreFromVendorRow extends StatelessWidget {
    const MoreFromVendorRow({super.key, required this.products, required this.localeName});

    static const maxItems = 6;

    final List<MenuProductDto> products;
    final String localeName;
  }
  ```
  `ItemSheetBody` (Task 6) is the only caller.

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('renders nothing for an empty list', (tester) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: MoreFromVendorRow(products: const [], localeName: 'fr_ML'))));
  expect(find.byType(MoreFromVendorRow), findsOneWidget);
  expect(find.byType(ListView), findsNothing);
});

testWidgets('shows each product name and formatted price, up to maxItems', (tester) async {
  final products = [for (var i = 0; i < 9; i++) buildProduct(id: 'p-$i', name: 'Dish $i', price: 1000 + i)];
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: MoreFromVendorRow(products: products, localeName: 'fr_ML'))));

  expect(find.textContaining('Dish'), findsNWidgets(MoreFromVendorRow.maxItems));
  expect(find.text('Dish 0'), findsOneWidget);
  expect(find.text('Dish 5'), findsOneWidget);
  expect(find.text('Dish 6'), findsNothing);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/more_from_vendor_row_test.dart`
Expected: FAIL — file does not exist.

- [ ] **Step 3: Implement `MoreFromVendorRow`**

Returns `const SizedBox.shrink()` when `products.isEmpty`. Otherwise a heading
(`AppLocalizations.of(context).moreFromVendorHeading` — add this one ARB key to `app_en.arb` and
`app_fr.arb`, English "More from this vendor" / French "Plus de ce vendeur") followed by a
fixed-height horizontal `ListView` over `products.take(maxItems)`, each item a fixed-width column:
`AmansiImageTile` (or an `Image.network` in a `ClipRRect` if a rectangular, non-square shape reads
better at this size — implementer's call), name (`maxLines: 2`), formatted price. No `onTap`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/more_from_vendor_row_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/more_from_vendor_row.dart apps/user/test/features/restaurant/presentation/more_from_vendor_row_test.dart apps/user/lib/l10n/app_en.arb apps/user/lib/l10n/app_fr.arb
git commit -m "feat(user-app): add the more-from-this-vendor row"
```

---

## Task 6: `ItemSheetBody` and `ItemSheet` integration

**Files:**
- Modify: `apps/user/lib/features/restaurant/presentation/widgets/item_sheet_body.dart`
- Modify: `apps/user/lib/features/restaurant/presentation/widgets/item_sheet.dart`
- Create: `apps/user/test/features/restaurant/presentation/item_sheet_body_test.dart`
- Modify: `apps/user/test/features/restaurant/presentation/restaurant_screen_test.dart`

**Interfaces:**
- Consumes: `ItemSizeQuantityBar` (Task 4), `MoreFromVendorRow` (Task 5),
  `ItemSelection.mergedSizeGroup`/`remainingOptionGroups` (Task 3), existing `OptionGroupCard`,
  `RatingSummaryDto` (existing, `.average`, `.count`), `restaurantMenuProvider` (existing),
  `RestaurantMenuDto.location`/`.allProducts` (existing).
- Produces:
  ```dart
  class ItemSheetBody extends StatefulWidget {
    const ItemSheetBody({
      super.key,
      required this.product,
      required this.actionLabel,
      required this.onSubmit,
      this.vendorName,
      this.vendorRating,
      this.otherProducts = const [],
    });

    final MenuProductDto product;
    final String Function(AppLocalizations l10n, String total) actionLabel;
    final ItemSubmit onSubmit;
    final String? vendorName;
    final RatingSummaryDto? vendorRating;
    final List<MenuProductDto> otherProducts;
  }
  ```
  No other file constructs `ItemSheetBody` except `ItemSheet` and this task's own test.

- [ ] **Step 1: Write the failing `ItemSheetBody` tests**

```dart
// apps/user/test/features/restaurant/presentation/item_sheet_body_test.dart
Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

testWidgets('shows the vendor name badge but no rating badge when there is no rating yet', (tester) async {
  await tester.pumpWidget(_host(ItemSheetBody(
    product: buildProduct(), actionLabel: (l10n, total) => total,
    onSubmit: (_, _) async => const ItemSubmission.added(),
    vendorName: 'Chez Fatou', vendorRating: null,
  )));
  expect(find.text('Chez Fatou'), findsOneWidget);
  expect(find.textContaining('★'), findsNothing);
});

testWidgets('shows a rating badge with the average and count when a rating exists', (tester) async {
  await tester.pumpWidget(_host(ItemSheetBody(
    product: buildProduct(), actionLabel: (l10n, total) => total,
    onSubmit: (_, _) async => const ItemSubmission.added(),
    vendorName: 'Chez Fatou', vendorRating: const RatingSummaryDto(average: 4.6, count: 328),
  )));
  expect(find.textContaining('4.6'), findsOneWidget);
  expect(find.textContaining('328'), findsOneWidget);
});

testWidgets('a size-eligible group renders in the merged bar, not as an OptionGroupCard', (tester) async {
  await tester.pumpWidget(_host(ItemSheetBody(
    product: buildProduct(optionGroups: [buildSizeGroup()]), actionLabel: (l10n, total) => total,
    onSubmit: (_, _) async => const ItemSubmission.added(),
  )));
  expect(find.byType(ItemSizeQuantityBar), findsOneWidget);
  expect(find.byType(OptionGroupCard), findsNothing);
});

testWidgets('a non-size-eligible group still renders as an OptionGroupCard below the bar', (tester) async {
  final toppings = OptionGroupDto(
    id: 'toppings', name: 'Toppings', required: true, minSelections: 1, maxSelections: 3,
    options: [OptionDto(id: 'cheese', name: 'Cheese', priceDelta: xof(100))],
  );
  await tester.pumpWidget(_host(ItemSheetBody(
    product: buildProduct(optionGroups: [toppings]), actionLabel: (l10n, total) => total,
    onSubmit: (_, _) async => const ItemSubmission.added(),
  )));
  expect(find.byType(ItemSizeQuantityBar), findsOneWidget);
  expect(find.byType(OptionGroupCard), findsOneWidget);
  expect(find.text('Toppings'), findsOneWidget);
});

testWidgets('otherProducts render in the more-from-vendor row', (tester) async {
  final current = buildProduct(id: 'p-1', name: 'Cheeseburger');
  final sibling = buildProduct(id: 'p-2', name: 'Fries');
  await tester.pumpWidget(_host(ItemSheetBody(
    product: current, actionLabel: (l10n, total) => total,
    onSubmit: (_, _) async => const ItemSubmission.added(),
    otherProducts: [sibling],
  )));
  expect(find.byType(MoreFromVendorRow), findsOneWidget);
  expect(find.text('Fries'), findsOneWidget);
});
```

(`ItemSheetBody` only displays whatever `otherProducts` it is given — it does not itself exclude
the current product. The exclusion happens in `ItemSheet`, Step 4 below, and is covered there by
an integration test in `restaurant_screen_test.dart`, Step 6.)

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_sheet_body_test.dart`
Expected: FAIL — new constructor parameters and new child widgets do not exist yet.

- [ ] **Step 3: Rewrite `ItemSheetBody`'s layout**

New build order inside the existing `SingleChildScrollView`/`Column`: hero gallery (unchanged
call) → `ItemSizeQuantityBar(sizeGroup: _selection.mergedSizeGroup, selection: _selection, localeName: localeName, onSizeSelected: _submitting ? null : (option) => setState(() => _selection.toggle(_selection.mergedSizeGroup!, option.id)), onIncrement: ..., onDecrement: ...)`
→ name + price row (unchanged) → description (unchanged) → badge row: a `Row` with a pill for
`widget.vendorName` when non-null, and a star-icon pill for `widget.vendorRating` when non-null
showing `'${rating.average} (${rating.count})'` → `for (final group in _selection.remainingOptionGroups) OptionGroupCard(...)`
(same as the current loop, just over the filtered list) → `MoreFromVendorRow(products: widget.otherProducts, localeName: localeName)`
→ error message (unchanged) → submit button (unchanged). Remove the old standalone
`Center(child: AmansiQuantityStepper(...))` block — quantity now lives inside
`ItemSizeQuantityBar`.

- [ ] **Step 4: Wire `ItemSheet` to supply the new data**

In `item_sheet.dart`, inside `ItemSheet.build`, add
`final menu = ref.watch(restaurantMenuProvider(locationId)).valueOrNull;` and pass
`vendorName: menu?.location.businessDisplayName`,
`vendorRating: menu?.location.rating`,
`otherProducts: menu?.allProducts.where((p) => p.id != product.id).toList() ?? const []` into the
`ItemSheetBody` it returns.

- [ ] **Step 5: Run the new tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/item_sheet_body_test.dart`
Expected: PASS.

- [ ] **Step 6: Update the two `restaurant_screen_test.dart` assertions this layout change breaks**

The existing default fixture's burger has exactly one option group, `buildSizeGroup()` (required,
single-choice, 2 options) — now size-eligible, so it moves into the merged bar and is no longer an
`AmansiSelectionTile`/`CupertinoListTile`/`ListTile`.

In `'uses Cupertino controls and a popup on iOS only'` (around line 379), replace:
```dart
expect(find.byType(CupertinoListTile), findsWidgets);
expect(find.byType(ListTile), findsNothing);
```
with:
```dart
expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsOneWidget);
expect(find.byType(SegmentedButton<String>), findsNothing);
```

In `'uses Material controls and a bottom sheet on Android only'` (around line 395), replace:
```dart
expect(find.byType(ListTile), findsWidgets);
expect(find.byType(CupertinoListTile), findsNothing);
```
with:
```dart
expect(find.byType(SegmentedButton<String>), findsOneWidget);
expect(find.byType(CupertinoSlidingSegmentedControl<String>), findsNothing);
```

Replace `'each option group is a card with its rule, whether it is required, and the price of
each option'` (around line 617) with two tests: one confirming the now-merged default size group
shows its options and price delta in the bar —
```dart
testWidgets('a size-eligible group shows its options and their price delta in the merged bar', (tester) async {
  await _pump(tester, _Setup());
  await _openBurger(tester);

  final l10n = _l10n(tester);
  expect(find.text('Regular'), findsOneWidget);
  expect(find.text('Large'), findsOneWidget);
  expect(find.text(l10n.priceDeltaLabel('500 FCFA')), findsOneWidget);
  expect(find.text('Size'), findsNothing);
});
```
and one new test giving the burger a *non*-eligible group (5 options) confirming `OptionGroupCard`
still renders as it does today:
```dart
testWidgets('a group that is not size-eligible still renders as an option card', (tester) async {
  final manyOptions = OptionGroupDto(
    id: 'variant', name: 'Variant', required: true, minSelections: 1, maxSelections: 1,
    options: [for (var i = 0; i < 5; i++) OptionDto(id: 'v-$i', name: 'Variant $i', priceDelta: xof(0))],
  );
  final storefront = FakeStorefrontRepository()
    ..menu = buildMenu(
      menuGroups: [
        MenuGroupDto(id: 'g-1', name: 'Burgers', products: [buildProduct(optionGroups: [manyOptions])]),
      ],
    );
  await _pump(tester, _Setup(storefront: storefront));
  await _openBurger(tester);

  final l10n = _l10n(tester);
  expect(find.text('Variant'), findsOneWidget);
  expect(find.byType(AmansiStatusPill), findsWidgets);
  expect(find.text(l10n.requiredOptionLabel), findsOneWidget);
});
```
Leave `'an optional group says it is optional'` (around line 633) untouched — its group is
`required: false`, never merge-eligible, so it is unaffected.

Add one new test confirming `ItemSheet`'s own exclusion (Step 4) works, using the default
fixture's two products (Cheeseburger, Water):
```dart
testWidgets('more-from-vendor excludes the product currently open', (tester) async {
  await _pump(tester, _Setup());
  await _openBurger(tester);

  expect(find.byType(MoreFromVendorRow), findsOneWidget);
  expect(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Water')), findsOneWidget);
  expect(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Cheeseburger')), findsNothing);
});
```

- [ ] **Step 7: Run the full file and verify everything passes**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/restaurant_screen_test.dart`
Expected: PASS, no other test in the file broken.

- [ ] **Step 8: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/item_sheet_body.dart apps/user/lib/features/restaurant/presentation/widgets/item_sheet.dart apps/user/test/features/restaurant/presentation/item_sheet_body_test.dart apps/user/test/features/restaurant/presentation/restaurant_screen_test.dart
git commit -m "feat(user-app): restyle the item sheet with the merged bar, vendor badges and related items"
```

---

## Task 7: `MenuProductGridCard`

**Files:**
- Create: `apps/user/lib/features/restaurant/presentation/widgets/menu_product_grid_card.dart`
- Test: Create `apps/user/test/features/restaurant/presentation/menu_product_grid_card_test.dart`

**Interfaces:**
- Consumes: `MenuProductDto` (existing), `AmansiTappable`, `AmansiAddButton` (existing, same as
  `MenuProductTile` uses today).
- Produces:
  ```dart
  class MenuProductGridCard extends StatelessWidget {
    const MenuProductGridCard({super.key, required this.product, required this.localeName, required this.onTap});

    final MenuProductDto product;
    final String localeName;
    final VoidCallback? onTap;
  }
  ```

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('shows the name, description, formatted price and an add button', (tester) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(
    body: MenuProductGridCard(product: buildProduct(name: 'Pepperoni Pizza', price: 7500), localeName: 'fr_ML', onTap: () {}),
  )));
  expect(find.text('Pepperoni Pizza'), findsOneWidget);
  expect(find.textContaining('7'), findsOneWidget); // formatted price contains the amount
  expect(find.byType(AmansiAddButton), findsOneWidget);
});

testWidgets('is dimmed and the add button is disabled when onTap is null', (tester) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(
    body: MenuProductGridCard(product: buildProduct(), localeName: 'fr_ML', onTap: null),
  )));
  final opacity = tester.widget<Opacity>(find.byType(Opacity));
  expect(opacity.opacity, lessThan(1));
  expect(tester.widget<AmansiAddButton>(find.byType(AmansiAddButton)).onPressed, isNull);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/menu_product_grid_card_test.dart`
Expected: FAIL — file does not exist.

- [ ] **Step 3: Implement `MenuProductGridCard`**

A `Opacity(opacity: onTap == null ? 0.5 : 1, child: AmansiTappable(onTap: onTap, child: ...))`
wrapping a rounded card (`AmansiColors.surface`, border `AmansiColors.surfaceMuted`, radius ~16):
an image spanning the card's full width at the top (fixed aspect ratio, e.g. 4:3, via
`Image.network(product.firstImageUrl, fit: BoxFit.cover)` inside a `ClipRRect` for the top
corners, with the same error fallback style `AmansiImageTile` uses), then padding with name
(`maxLines: 2`), description (`maxLines: 2`, muted), and a bottom row with the formatted price and
`AmansiAddButton(onPressed: onTap, diameter: 26, iconSize: 16, outlined: true)` — same add-button
configuration `MenuProductTile` uses today.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/menu_product_grid_card_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/menu_product_grid_card.dart apps/user/test/features/restaurant/presentation/menu_product_grid_card_test.dart
git commit -m "feat(user-app): add the image-forward menu grid card"
```

---

## Task 8: `MenuSectionBlock` renders a 2-column grid

**Files:**
- Modify: `apps/user/lib/features/restaurant/presentation/widgets/menu_section_block.dart`
- Test: Create `apps/user/test/features/restaurant/presentation/menu_section_block_test.dart`

**Interfaces:**
- Consumes: `MenuProductGridCard` (Task 7), `MenuSection` (existing).

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('renders one grid card per product in a 2-column grid', (tester) async {
  final section = MenuSection(id: 's-1', title: 'Burgers', products: [buildProduct(id: 'p-1'), buildProduct(id: 'p-2')]);
  await tester.pumpWidget(MaterialApp(home: Scaffold(
    body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (_) {}),
  )));
  expect(find.byType(MenuProductGridCard), findsNWidgets(2));
  expect(find.byType(GridView), findsOneWidget);
  final grid = tester.widget<GridView>(find.byType(GridView));
  expect((grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount, 2);
});

testWidgets('tapping a card calls onProductTap with that product', (tester) async {
  final product = buildProduct(id: 'p-1');
  final section = MenuSection(id: 's-1', title: 'Burgers', products: [product]);
  MenuProductDto? tapped;
  await tester.pumpWidget(MaterialApp(home: Scaffold(
    body: MenuSectionBlock(section: section, localeName: 'fr_ML', onProductTap: (p) => tapped = p),
  )));
  await tester.tap(find.byType(MenuProductGridCard));
  expect(tapped?.id, 'p-1');
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/menu_section_block_test.dart`
Expected: FAIL — `MenuSectionBlock` still renders `MenuProductTile` in a `Column`, no `GridView`.

- [ ] **Step 3: Replace the product list with a grid**

Keep the existing section-title header. Replace the
`for (final (index, product) in section.products.indexed) ...` `Column` children with a
non-scrolling `GridView.builder` (`shrinkWrap: true`, `physics: NeverScrollableScrollPhysics()`,
`gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, ...)`) whose
`itemBuilder` returns `MenuProductGridCard(product: section.products[index], localeName: localeName, onTap: tap == null ? null : () => tap(section.products[index]))`.
Cross-axis spacing/main-axis spacing/`childAspectRatio` are the implementer's call, matched against
the approved mockup.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/restaurant/presentation/menu_section_block_test.dart`
Expected: PASS.

- [ ] **Step 5: Run the whole `apps/user` test suite**

Run: `cd apps/user && flutter test`
Expected: PASS. In particular, `restaurant_menu_sliver_test.dart` and `restaurant_screen_test.dart`
(which render `MenuSectionBlock` indirectly) still pass, since neither asserts `MenuProductTile`
or a list layout by type — confirm this by reading their output, not by assumption.

- [ ] **Step 6: Commit**

```bash
git add apps/user/lib/features/restaurant/presentation/widgets/menu_section_block.dart apps/user/test/features/restaurant/presentation/menu_section_block_test.dart
git commit -m "feat(user-app): menu list becomes a 2-column image-forward grid"
```

---

## Final check (not a commit)

- [ ] Run `cd apps/user && flutter analyze` and `cd packages/design_system && flutter analyze` —
  both clean.
- [ ] Run `cd apps/user && flutter test` and `cd packages/design_system && flutter test` in full —
  both green.
- [ ] Confirm `dish_picker_sheet.dart` and any of its tests were never touched and still pass.
- [ ] Update `REVIEW.md` / `CLAUDE.md`'s "Implemented today" line for `apps/user` only if this
  redesign is judged to change what counts as "built" for the customer app's storefront screens —
  Project Owner's call, not assumed here.
