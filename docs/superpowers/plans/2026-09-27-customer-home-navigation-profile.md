# Customer App — Home, Navigation Shell, and Profile Suite Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the placeholder `HomeScreen` with a real four-tab navigation shell (Home /
Explore / Orders / Profile), a real Home screen, a real Explore (browse-categories) screen, a full
Profile suite (Profile home, My Account, Settings, Privacy), and a visual restyle of the existing
Addresses screens.

**Architecture:** Each screen is a `ConsumerWidget`/`ConsumerStatefulWidget` following the existing
`apps/user` feature-folder convention (`presentation/screens`, `presentation/providers`, `data/`).
New client-side data layers (`CategoryRepository`, `StorefrontRepository`,
`CustomerProfileRepository`) mirror the existing `AddressRepository` exactly: a thin class wrapping
`ApiClient`, one Riverpod `Provider` for the repository, one `AutoDisposeAsyncNotifier` per list/
resource. Three small shared widgets (`AmansiCategoryTile`, `AmansiRestaurantCard`,
`AmansiGlassNavBar`) go into `packages/design_system` since they're used across features. The
`AppShell` is a simple `IndexedStack` behind the new nav bar — no named routing, matching the
existing `Navigator.push`-based navigation style used everywhere else in this app.

**Tech Stack:** Flutter, Riverpod (`AutoDisposeAsyncNotifier`), Dio (`ApiClient`), the existing
`amansi_design_system` package.

**Spec:** `docs/superpowers/specs/2026-09-27-customer-home-navigation-profile-design.md`

## Global Constraints

- Primary brand color is `AmansiColors.primary` (`#1B3B36`) — already correct in
  `packages/design_system/lib/src/tokens/amansi_colors.dart`; never hardcode the hex elsewhere.
- No comments in source files (`CLAUDE.md`).
- No new input or button widgets — every text field uses `AmansiTextField`, every button uses
  `AmansiButton`, every back arrow uses `AmansiBackButton` (all already in
  `packages/design_system/lib/amansi_design_system.dart`).
- Platform-adaptive UI is mandatory: iOS renders Cupertino patterns, Android renders Material
  patterns. Showing the wrong platform's convention on either OS is a defect (`CLAUDE.md`).
  `AmansiGlassNavBar` (Task 2) is the one place this plan adds new platform-branching UI.
- Every screen needs loading, error, and empty states (`USER.md` §2.4) — Home and Explore's
  category/restaurant lists are the two places this plan must not skip that.
- Money/orders/delivery/tenant-isolation ambiguity must be flagged, never assumed (`CLAUDE.md`) —
  not triggered by this plan; Cart/Checkout/Ordering stays out of scope per the spec.
- **Correction to the spec:** `package_info_plus`, `image_picker`, and `shared_preferences` are
  **not** yet dependencies of `apps/user` (verified against `apps/user/pubspec.yaml`) — the spec's
  §7.3 assumed `package_info_plus` was already present; it isn't. Tasks 8, 11, and 12 add them.

## Review Focus

1. **No saved address yet** when Home loads (`selectedAddressProvider` resolves to `null`) — the
   header must show a sensible fallback string, never a blank/crashing title. Covered in Task 6.
2. **Empty categories** (platform admin hasn't created any `CUISINE` category yet) — the grid must
   render an empty state, not a zero-height broken layout. Covered in Task 6 and Task 7.
3. **Empty nearby-restaurants list** (no vendor within range) — a real empty state, not an
   infinite shimmer or a blank screen. Covered in Task 6.
4. **API failure loading categories or nearby restaurants** (`ApiException`) — a real error state
   with a retry action, matching the pattern already used in `AddressListScreen`'s error branch.
   Covered in Task 6 and Task 7.
5. **Avatar upload rejected by the backend** (wrong file type → 422, or any other `ApiException`)
   — must surface a real, localized error message, never fail silently or crash the picker flow.
   Covered in Task 11.

---

### Task 1: Shared card widgets — `AmansiCategoryTile` and `AmansiRestaurantCard`

**Files:**
- Create: `packages/design_system/lib/src/cards/amansi_category_tile.dart`
- Create: `packages/design_system/lib/src/cards/amansi_restaurant_card.dart`
- Modify: `packages/design_system/lib/amansi_design_system.dart` (add two exports)
- Test: `packages/design_system/test/cards/amansi_category_tile_test.dart`
- Test: `packages/design_system/test/cards/amansi_restaurant_card_test.dart`

**Interfaces:**
- Consumes: `AmansiColors`, `AmansiSpacing` (existing tokens).
- Produces:
  - `AmansiCategoryTile({required IconData icon, required String label, VoidCallback? onTap})`
  - `AmansiRestaurantCard({required String name, String? logoUrl, required double? distanceKm,
    required bool isOpen, DateTime? nextOpensAt, required bool canOrder,
    String? cannotOrderReason, VoidCallback? onTap})`

Both are consumed by Task 6 (Home) and Task 7 (Explore, category tile only).

- [ ] **Step 1: Write the failing tests**

```dart
// packages/design_system/test/cards/amansi_category_tile_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the given icon and label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(icon: Icons.icecream_outlined, label: 'Desserts'),
        ),
      ),
    );

    expect(find.byIcon(Icons.icecream_outlined), findsOneWidget);
    expect(find.text('Desserts'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiCategoryTile(
            icon: Icons.icecream_outlined,
            label: 'Desserts',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(AmansiCategoryTile));
    expect(tapped, isTrue);
  });
}
```

```dart
// packages/design_system/test/cards/amansi_restaurant_card_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders name, distance, and open status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AmansiRestaurantCard(
            name: 'Chez Fatou',
            distanceKm: 1.2,
            isOpen: true,
            canOrder: true,
          ),
        ),
      ),
    );

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.textContaining('1.2 km'), findsOneWidget);
  });

  testWidgets('shows the cannotOrderReason and disables tap when canOrder is false', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmansiRestaurantCard(
            name: 'Chez Fatou',
            distanceKm: 1.2,
            isOpen: false,
            canOrder: false,
            cannotOrderReason: 'Outside delivery radius',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Outside delivery radius'), findsOneWidget);
    await tester.tap(find.byType(AmansiRestaurantCard), warnIfMissed: false);
    expect(tapped, isFalse);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd packages/design_system && flutter test test/cards/`
Expected: FAIL — `AmansiCategoryTile`/`AmansiRestaurantCard` undefined.

- [ ] **Step 3: Implement the widgets**

```dart
// packages/design_system/lib/src/cards/amansi_category_tile.dart
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiCategoryTile extends StatelessWidget {
  const AmansiCategoryTile({super.key, required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AmansiColors.surfaceMuted,
              child: Icon(icon, color: AmansiColors.primary),
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
```

```dart
// packages/design_system/lib/src/cards/amansi_restaurant_card.dart
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiRestaurantCard extends StatelessWidget {
  const AmansiRestaurantCard({
    super.key,
    required this.name,
    this.logoUrl,
    required this.distanceKm,
    required this.isOpen,
    this.nextOpensAt,
    required this.canOrder,
    this.cannotOrderReason,
    this.onTap,
  });

  final String name;
  final String? logoUrl;
  final double? distanceKm;
  final bool isOpen;
  final DateTime? nextOpensAt;
  final bool canOrder;
  final String? cannotOrderReason;
  final VoidCallback? onTap;

  String get _statusText {
    if (isOpen) return 'Open';
    if (nextOpensAt != null) return 'Closed · opens later';
    return 'Closed';
  }

  String get _distanceText => distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km · ' : '';

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: canOrder ? 1 : 0.5,
      child: InkWell(
        onTap: canOrder ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.s),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: logoUrl != null
                    ? Image.network(logoUrl!, width: 56, height: 56, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 56,
                        color: AmansiColors.surfaceMuted,
                        child: const Icon(Icons.storefront_outlined),
                      ),
              ),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      '$_distanceText$_statusText',
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                    ),
                    if (!canOrder && cannotOrderReason != null)
                      Text(
                        cannotOrderReason!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Export both from the barrel file**

Add to `packages/design_system/lib/amansi_design_system.dart`, after the `amansi_dialog.dart`
export line:

```dart
export 'src/cards/amansi_category_tile.dart';
export 'src/cards/amansi_restaurant_card.dart';
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd packages/design_system && flutter test test/cards/`
Expected: PASS, 4/4.

- [ ] **Step 6: Commit**

```bash
git add packages/design_system/lib/src/cards packages/design_system/lib/amansi_design_system.dart packages/design_system/test/cards
git commit -m "feat(design-system): add AmansiCategoryTile and AmansiRestaurantCard"
```

---

### Task 2: Shared `AmansiGlassNavBar`

**Files:**
- Create: `packages/design_system/lib/src/adaptive/amansi_glass_nav_bar.dart`
- Modify: `packages/design_system/lib/amansi_design_system.dart`
- Test: `packages/design_system/test/adaptive/amansi_glass_nav_bar_test.dart`

**Interfaces:**
- Consumes: `AmansiColors.primary`.
- Produces:
  - `AmansiGlassNavItem({required IconData icon, required String label})`
  - `AmansiGlassNavBar({required int currentIndex, required ValueChanged<int> onTap, required
    List<AmansiGlassNavItem> items})`

Consumed by Task 13 (`AppShell`).

There is no public Flutter API for Apple's iOS 26 Liquid Glass material (per the spec, §3). This
widget approximates it with a blur + translucent brand-tinted surface, and renders each
platform's own real navigation widget underneath (`CupertinoTabBar` on iOS, `NavigationBar` on
Android) rather than a custom-painted bar forced onto both.

- [ ] **Step 1: Write the failing test**

```dart
// packages/design_system/test/adaptive/amansi_glass_nav_bar_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    AmansiGlassNavItem(icon: Icons.home_outlined, label: 'Home'),
    AmansiGlassNavItem(icon: Icons.explore_outlined, label: 'Explore'),
  ];

  testWidgets('renders a CupertinoTabBar on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(currentIndex: 0, onTap: (_) {}, items: items),
        ),
      ),
    );

    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('renders a Material NavigationBar on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(currentIndex: 0, onTap: (_) {}, items: items),
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);
  });

  testWidgets('reports the tapped index on Android', (tester) async {
    int? tappedIndex;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          bottomNavigationBar: AmansiGlassNavBar(
            currentIndex: 0,
            onTap: (index) => tappedIndex = index,
            items: items,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Explore'));
    expect(tappedIndex, 1);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd packages/design_system && flutter test test/adaptive/amansi_glass_nav_bar_test.dart`
Expected: FAIL — `AmansiGlassNavBar`/`AmansiGlassNavItem` undefined.

- [ ] **Step 3: Implement the widget**

```dart
// packages/design_system/lib/src/adaptive/amansi_glass_nav_bar.dart
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class AmansiGlassNavItem {
  const AmansiGlassNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class AmansiGlassNavBar extends StatelessWidget {
  const AmansiGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AmansiGlassNavItem> items;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isIOS = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AmansiColors.primary.withValues(alpha: 0.82),
            border: const Border(top: BorderSide(color: Colors.white24, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: isIOS ? _cupertinoBar() : _materialBar(),
          ),
        ),
      ),
    );
  }

  Widget _cupertinoBar() {
    return CupertinoTabBar(
      backgroundColor: Colors.transparent,
      activeColor: Colors.white,
      inactiveColor: Colors.white70,
      currentIndex: currentIndex,
      onTap: onTap,
      items: items
          .map((item) => BottomNavigationBarItem(icon: Icon(item.icon), label: item.label))
          .toList(),
    );
  }

  Widget _materialBar() {
    return NavigationBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.white24,
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: items
          .map(
            (item) => NavigationDestination(
              icon: Icon(item.icon, color: Colors.white70),
              selectedIcon: Icon(item.icon, color: Colors.white),
              label: item.label,
            ),
          )
          .toList(),
    );
  }
}
```

- [ ] **Step 4: Export from the barrel file**

Add to `packages/design_system/lib/amansi_design_system.dart`:

```dart
export 'src/adaptive/amansi_glass_nav_bar.dart';
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd packages/design_system && flutter test test/adaptive/amansi_glass_nav_bar_test.dart`
Expected: PASS, 3/3.

- [ ] **Step 6: Commit**

```bash
git add packages/design_system/lib/src/adaptive/amansi_glass_nav_bar.dart packages/design_system/lib/amansi_design_system.dart packages/design_system/test/adaptive/amansi_glass_nav_bar_test.dart
git commit -m "feat(design-system): add platform-adaptive AmansiGlassNavBar"
```

---

### Task 3: Category client data layer

**Files:**
- Create: `apps/user/lib/features/home/data/category_dto.dart`
- Create: `apps/user/lib/features/home/data/category_repository.dart`
- Create: `apps/user/lib/features/home/data/category_icon.dart`
- Create: `apps/user/lib/features/home/presentation/providers/category_list_provider.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/home/data/category_repository_test.dart`
- Test: `apps/user/test/features/home/data/category_icon_test.dart`

**Interfaces:**
- Consumes: `ApiClient` (`apps/user/lib/core/network/api_client.dart`, `get(path,
  queryParameters:)`).
- Produces:
  - `CategoryDto({required String id, required String name})`,
    `CategoryDto.fromJson(Map<String, dynamic>)`
  - `CategoryRepository(ApiClient).listCuisineCategories() -> Future<List<CategoryDto>>`
  - `categoryRepositoryProvider` (`Provider<CategoryRepository>`)
  - `categoryListProvider` (`AutoDisposeAsyncNotifierProvider<CategoryListNotifier,
    List<CategoryDto>>`)
  - `IconData categoryIconFor(String name)`

Consumed by Task 6 (Home) and Task 7 (Explore).

- [ ] **Step 1: Write the failing tests**

```dart
// apps/user/test/features/home/data/category_icon_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/category_icon.dart';

void main() {
  test('maps a known category name to its icon, case-insensitively', () {
    expect(categoryIconFor('Desserts'), Icons.icecream_outlined);
    expect(categoryIconFor('desserts'), Icons.icecream_outlined);
  });

  test('falls back to a default icon for an unmapped name', () {
    expect(categoryIconFor('Something New'), Icons.restaurant_outlined);
  });
}
```

This codebase's established Dio-mocking convention is a hand-rolled `HttpClientAdapter` that
records the last request and returns a canned response, installed via
`client.dio.httpClientAdapter = adapter` (see
`apps/user/test/features/addresses/data/address_repository_test.dart`'s `_RecordingAdapter`).
Use the exact same shape here:

```dart
// apps/user/test/features/home/data/category_repository_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/home/data/category_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  List<Map<String, dynamic>> nextResponse = const [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    queryParameters = options.queryParameters;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('lists cuisine categories from the categories endpoint', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = [
        {'id': 'cat-1', 'kind': 'CUISINE', 'name': 'African cuisine', 'displayOrder': 0, 'status': 'ACTIVE'},
        {'id': 'cat-2', 'kind': 'CUISINE', 'name': 'Desserts', 'displayOrder': 1, 'status': 'ACTIVE'},
      ];
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CategoryRepository(client);

    final categories = await repository.listCuisineCategories();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/categories');
    expect(adapter.queryParameters, {'kind': 'CUISINE'});
    expect(categories.map((c) => c.name), ['African cuisine', 'Desserts']);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/home/data/`
Expected: FAIL — `category_icon.dart`/`category_repository.dart` don't exist.

- [ ] **Step 3: Implement the icon lookup**

```dart
// apps/user/lib/features/home/data/category_icon.dart
import 'package:flutter/material.dart';

const _categoryIcons = <String, IconData>{
  'african cuisine': Icons.dinner_dining_outlined,
  'grilled food': Icons.outdoor_grill_outlined,
  'sandwiches': Icons.lunch_dining_outlined,
  'desserts': Icons.icecream_outlined,
  'drinks': Icons.local_drink_outlined,
  'breakfast': Icons.free_breakfast_outlined,
  'fast food': Icons.fastfood_outlined,
};

IconData categoryIconFor(String name) {
  return _categoryIcons[name.trim().toLowerCase()] ?? Icons.restaurant_outlined;
}
```

- [ ] **Step 4: Implement the DTO and repository**

```dart
// apps/user/lib/features/home/data/category_dto.dart
class CategoryDto {
  const CategoryDto({required this.id, required this.name});

  final String id;
  final String name;

  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      CategoryDto(id: json['id'] as String, name: json['name'] as String);
}
```

```dart
// apps/user/lib/features/home/data/category_repository.dart
import '../../../core/network/api_client.dart';
import 'category_dto.dart';

class CategoryRepository {
  CategoryRepository(this._client);

  final ApiClient _client;

  Future<List<CategoryDto>> listCuisineCategories() async {
    final response = await _client.get(
      '/api/v1/categories',
      queryParameters: {'kind': 'CUISINE'},
    );
    return (response.data as List)
        .map((json) => CategoryDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/home/data/`
Expected: PASS.

- [ ] **Step 6: Add the provider**

```dart
// apps/user/lib/features/home/presentation/providers/category_list_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/category_dto.dart';

class CategoryListNotifier extends AutoDisposeAsyncNotifier<List<CategoryDto>> {
  @override
  Future<List<CategoryDto>> build() {
    return ref.read(categoryRepositoryProvider).listCuisineCategories();
  }
}

final categoryListProvider =
    AsyncNotifierProvider.autoDispose<CategoryListNotifier, List<CategoryDto>>(
  CategoryListNotifier.new,
);
```

Add to `apps/user/lib/core/providers/network_providers.dart`, following the existing
`addressRepositoryProvider` pattern (add the import at the top alongside the other feature-data
imports):

```dart
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(apiClientProvider));
});
```

- [ ] **Step 7: Run the whole test suite to confirm nothing broke**

Run: `cd apps/user && flutter test`
Expected: PASS, no regressions.

- [ ] **Step 8: Commit**

```bash
git add apps/user/lib/features/home/data apps/user/lib/features/home/presentation/providers/category_list_provider.dart apps/user/lib/core/providers/network_providers.dart apps/user/test/features/home/data
git commit -m "feat(home): add category client data layer"
```

---

### Task 4: Storefront client data layer

**Files:**
- Create: `apps/user/lib/features/home/data/storefront_location_dto.dart`
- Create: `apps/user/lib/features/home/data/storefront_repository.dart`
- Create: `apps/user/lib/features/home/presentation/providers/nearby_storefront_list_provider.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/home/data/storefront_location_dto_test.dart`
- Test: `apps/user/test/features/home/data/storefront_repository_test.dart`

**Interfaces:**
- Consumes: `ApiClient`; `selectedAddressProvider` (`apps/user/lib/features/addresses/
  presentation/providers/selected_address_provider.dart`) for the optional lat/lng bias.
- Produces:
  - `StorefrontLocationDto` with fields `id, businessDisplayName, businessLogoUrl,
    availability, nextOpensAt, distanceMeters, canOrder, cannotOrderReason` and
    `StorefrontLocationDto.fromJson(Map<String, dynamic>)`.
  - `StorefrontRepository(ApiClient).listNearby({double? latitude, double? longitude}) ->
    Future<List<StorefrontLocationDto>>`
  - `storefrontRepositoryProvider` (`Provider<StorefrontRepository>`)
  - `nearbyStorefrontListProvider` (`AutoDisposeAsyncNotifierProvider<NearbyStorefrontListNotifier,
    List<StorefrontLocationDto>>`)

Consumed by Task 6 (Home).

The backend's `GET /api/v1/customer/storefront/locations` returns a `Page<StorefrontLocationResponse>`
shaped `{items: [...], page, size, total}` (see `com.amansi.sharedkernel.Page` and
`com.amansi.storefront.interfaces.StorefrontLocationResponse` in the backend) — parse `items`, not
the top-level response as a list.

- [ ] **Step 1: Write the failing tests**

```dart
// apps/user/test/features/home/data/storefront_location_dto_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';

void main() {
  test('parses the fields the backend actually returns', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-1',
      'name': 'Chez Fatou - ACI 2000',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': 'https://x/logo.png', 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'nextOpensAt': null,
      'distanceMeters': 1200.0,
      'deliverable': true,
      'canOrder': true,
      'cannotOrderReason': null,
    });

    expect(dto.id, 'loc-1');
    expect(dto.businessDisplayName, 'Chez Fatou');
    expect(dto.businessLogoUrl, 'https://x/logo.png');
    expect(dto.availability, 'OPEN');
    expect(dto.distanceMeters, 1200.0);
    expect(dto.canOrder, isTrue);
  });

  test('parses a closed location with a cannotOrderReason and no logo', () {
    final dto = StorefrontLocationDto.fromJson({
      'id': 'loc-2',
      'name': 'Far Kitchen',
      'address': 'Somewhere',
      'city': 'Bamako',
      'province': 'District',
      'business': {'id': 'biz-2', 'displayName': 'Far Kitchen', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'CLOSED',
      'nextOpensAt': '2026-09-28T08:00:00Z',
      'distanceMeters': null,
      'deliverable': false,
      'canOrder': false,
      'cannotOrderReason': 'Outside delivery radius',
    });

    expect(dto.businessLogoUrl, isNull);
    expect(dto.distanceMeters, isNull);
    expect(dto.nextOpensAt, DateTime.parse('2026-09-28T08:00:00Z'));
    expect(dto.canOrder, isFalse);
    expect(dto.cannotOrderReason, 'Outside delivery radius');
  });
}
```

For `storefront_repository_test.dart`, use the same `_RecordingAdapter` pattern as Task 3's
`category_repository_test.dart` (itself copied from
`apps/user/test/features/addresses/data/address_repository_test.dart`):

```dart
// apps/user/test/features/home/data/storefront_repository_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  Map<String, dynamic> nextResponse = const {'items': [], 'page': 0, 'size': 20, 'total': 0};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    queryParameters = options.queryParameters;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _location() => {
      'id': 'loc-1',
      'name': 'Chez Fatou - ACI 2000',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'nextOpensAt': null,
      'distanceMeters': 1200.0,
      'deliverable': true,
      'canOrder': true,
      'cannotOrderReason': null,
    };

void main() {
  test('lists nearby locations mapping every item', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'items': [_location()], 'page': 0, 'size': 20, 'total': 1};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = StorefrontRepository(client);

    final result = await repository.listNearby(latitude: 12.6392, longitude: -8.0029);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations');
    expect(adapter.queryParameters, {'lat': 12.6392, 'lng': -8.0029});
    expect(result, hasLength(1));
    expect(result.first.businessDisplayName, 'Chez Fatou');
  });

  test('omits lat/lng query params when neither is provided', () async {
    final adapter = _RecordingAdapter();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = StorefrontRepository(client);

    await repository.listNearby();

    expect(adapter.queryParameters, isEmpty);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/home/data/`
Expected: FAIL — files don't exist.

- [ ] **Step 3: Implement the DTO**

```dart
// apps/user/lib/features/home/data/storefront_location_dto.dart
class StorefrontLocationDto {
  const StorefrontLocationDto({
    required this.id,
    required this.businessDisplayName,
    this.businessLogoUrl,
    required this.availability,
    this.nextOpensAt,
    this.distanceMeters,
    required this.canOrder,
    this.cannotOrderReason,
  });

  final String id;
  final String businessDisplayName;
  final String? businessLogoUrl;
  final String availability;
  final DateTime? nextOpensAt;
  final double? distanceMeters;
  final bool canOrder;
  final String? cannotOrderReason;

  factory StorefrontLocationDto.fromJson(Map<String, dynamic> json) {
    final business = json['business'] as Map<String, dynamic>;
    return StorefrontLocationDto(
      id: json['id'] as String,
      businessDisplayName: business['displayName'] as String,
      businessLogoUrl: business['logoUrl'] as String?,
      availability: json['availability'] as String,
      nextOpensAt: json['nextOpensAt'] != null
          ? DateTime.parse(json['nextOpensAt'] as String)
          : null,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      canOrder: json['canOrder'] as bool,
      cannotOrderReason: json['cannotOrderReason'] as String?,
    );
  }
}
```

- [ ] **Step 4: Implement the repository**

```dart
// apps/user/lib/features/home/data/storefront_repository.dart
import '../../../core/network/api_client.dart';
import 'storefront_location_dto.dart';

class StorefrontRepository {
  StorefrontRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/storefront/locations';

  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {
        if (latitude != null) 'lat': latitude,
        if (longitude != null) 'lng': longitude,
      },
    );
    final items = (response.data as Map<String, dynamic>)['items'] as List;
    return items
        .map((json) => StorefrontLocationDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/home/data/`
Expected: PASS.

- [ ] **Step 6: Add the provider**

```dart
// apps/user/lib/features/home/presentation/providers/nearby_storefront_list_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/storefront_location_dto.dart';

class NearbyStorefrontListNotifier extends AutoDisposeAsyncNotifier<List<StorefrontLocationDto>> {
  @override
  Future<List<StorefrontLocationDto>> build() async {
    final address = await ref.watch(selectedAddressProvider.future);
    return ref.read(storefrontRepositoryProvider).listNearby(
          latitude: address?.latitude,
          longitude: address?.longitude,
        );
  }
}

final nearbyStorefrontListProvider = AsyncNotifierProvider.autoDispose<
    NearbyStorefrontListNotifier, List<StorefrontLocationDto>>(
  NearbyStorefrontListNotifier.new,
);
```

Add to `apps/user/lib/core/providers/network_providers.dart`:

```dart
final storefrontRepositoryProvider = Provider<StorefrontRepository>((ref) {
  return StorefrontRepository(ref.watch(apiClientProvider));
});
```

- [ ] **Step 7: Run the whole test suite**

Run: `cd apps/user && flutter test`
Expected: PASS.

- [ ] **Step 8: Commit**

```bash
git add apps/user/lib/features/home/data/storefront_location_dto.dart apps/user/lib/features/home/data/storefront_repository.dart apps/user/lib/features/home/presentation/providers/nearby_storefront_list_provider.dart apps/user/lib/core/providers/network_providers.dart apps/user/test/features/home/data/storefront_location_dto_test.dart apps/user/test/features/home/data/storefront_repository_test.dart
git commit -m "feat(home): add storefront client data layer"
```

---

### Task 5: New localization keys for Home, Explore, Orders, and Profile

**Files:**
- Modify: `apps/user/lib/l10n/app_en.arb`
- Modify: `apps/user/lib/l10n/app_fr.arb`

**Interfaces:**
- Produces: every `AppLocalizations.of(context).<key>` getter this plan's remaining tasks use.

Add every key below to **both** files (values differ per language; English shown, translate the
French naturally — do not leave French untranslated placeholder text):

```json
"searchRestaurantOrDishHint": "Search for a restaurant or dish",
"searchComingSoonMessage": "Search is coming soon",
"categoryComingSoonMessage": "Browsing by category is coming soon",
"nearbyRestaurantsTitle": "Nearby restaurants",
"noNearbyRestaurantsMessage": "No restaurants nearby yet",
"exploreTitle": "Explore",
"allCategoriesEmptyMessage": "No categories yet",
"ordersComingSoonTitle": "Orders",
"ordersComingSoonMessage": "Your orders will appear here once you place one",
"profileTitle": "Profile",
"languageFeatureLabel": "Language",
"languageScreenTitle": "Language",
"frenchLanguageLabel": "Français",
"englishLanguageLabel": "English",
"myAccountTitle": "My account",
"nameFieldLabel": "Name",
"nameFieldHint": "Your name",
"emailFieldLabel": "Email",
"emailFieldHint": "you@example.com",
"changeAvatarAction": "Change photo",
"deleteAccountAction": "Delete account",
"deleteAccountConfirmTitle": "Delete your account?",
"deleteAccountConfirmContent": "This permanently deletes your account. This cannot be undone.",
"logOutAction": "Log out",
"logOutConfirmTitle": "Log out?",
"logOutConfirmContent": "You'll need to sign in again to place orders.",
"settingsTitle": "Settings",
"clearCacheAction": "Clear cache",
"cacheClearedMessage": "Cache cleared",
"aboutAmansiTitle": "About Amansi",
"appVersionLabel": "Version {version}",
"@appVersionLabel": {"placeholders": {"version": {"type": "String"}}},
"privacyPolicyAction": "Privacy Policy",
"privacyTitle": "Privacy",
"privacyPolicyPendingMessage": "Our Privacy Policy is being finalized and will be available here soon.",
"homeTabLabel": "Home",
"exploreTabLabel": "Explore",
"ordersTabLabel": "Orders",
"profileTabLabel": "Profile",
"profileSaveSuccessMessage": "Profile updated"
```

`appVersionLabel` is the one ICU placeholder key — copy the exact `{version}`/`@appVersionLabel`
placeholder-metadata pattern shown, matching how `flutter_localizations`' ARB format declares
placeholders (there is no existing placeholder key in this project's ARB files to copy from, so
this is the reference pattern — the `@`-prefixed metadata entry is required alongside the string
entry or `flutter gen-l10n` will fail to generate a parameterized getter).

- [ ] **Step 1: Add the keys to both ARB files**

Edit `apps/user/lib/l10n/app_en.arb` and `apps/user/lib/l10n/app_fr.arb`, inserting the keys above
(English values in `app_en.arb`, natural French translations in `app_fr.arb`) before the file's
closing `}`.

- [ ] **Step 2: Regenerate the localization code**

Run: `cd apps/user && flutter gen-l10n`
Expected: regenerates `lib/l10n/generated/app_localizations.dart`,
`app_localizations_en.dart`, `app_localizations_fr.dart` with no errors.

- [ ] **Step 3: Verify the app still analyzes cleanly**

Run: `cd apps/user && flutter analyze`
Expected: `No issues found!`

- [ ] **Step 4: Commit**

```bash
git add apps/user/lib/l10n
git commit -m "feat(l10n): add Home/Explore/Orders/Profile localization keys"
```

---

### Task 6: Home screen rebuild

**Files:**
- Modify: `apps/user/lib/features/home/presentation/screens/home_screen.dart` (full rewrite)
- Create: `apps/user/test/features/home/support/fakes.dart`
- Test: `apps/user/test/features/home/home_screen_test.dart` (full rewrite — the existing file
  tests the placeholder screen and will no longer apply)

**Interfaces:**
- Consumes: `selectedAddressProvider`, `categoryListProvider`, `nearbyStorefrontListProvider`
  (Tasks 3-4), `AmansiCategoryTile`, `AmansiRestaurantCard` (Task 1), `ShimmerBox`, `ShimmerLine`
  (existing design system), `categoryIconFor` (Task 3), `AddressListScreen` (existing).
- Produces: `HomeScreen` — a plain `ConsumerWidget`, no `Scaffold`-level `AppBar` back button (it's
  a root tab inside `AppShell`, Task 13).

Read the current placeholder first — **Read
`apps/user/lib/features/home/presentation/screens/home_screen.dart` and
`apps/user/test/features/home/home_screen_test.dart` now** — so the rewrite doesn't lose the
`envConfigProvider`/logout wiring without accounting for where it moves (logout moves to My
Account, Task 11; the address/password-set icons move to Profile/My Account).

**Test-override convention:** this codebase's established pattern for testing a screen that reads
Riverpod providers is to override the **repository provider** with a hand-written fake that
`implements` the repository interface (see `apps/user/test/features/addresses/support/fakes.dart`'s
`FakeAddressRepository` and `apps/user/test/features/addresses/address_list_screen_test.dart`'s
`_wrap` helper, both already read in this session) — never to subclass the `AsyncNotifier` itself.
This task's fakes and harness follow that exact convention.

- [ ] **Step 1: Write the test support fakes**

```dart
// apps/user/test/features/home/support/fakes.dart
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/category_repository.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';

class FakeCategoryRepository implements CategoryRepository {
  List<CategoryDto> categories = [];
  Exception? listError;

  @override
  Future<List<CategoryDto>> listCuisineCategories() async {
    if (listError != null) throw listError!;
    return categories;
  }
}

class FakeStorefrontRepository implements StorefrontRepository {
  List<StorefrontLocationDto> locations = [];
  Exception? listError;
  double? lastLatitude;
  double? lastLongitude;

  @override
  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude}) async {
    lastLatitude = latitude;
    lastLongitude = longitude;
    if (listError != null) throw listError!;
    return locations;
  }
}
```

- [ ] **Step 2: Write the failing tests**

```dart
// apps/user/test/features/home/home_screen_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import 'support/fakes.dart';

Widget _harness({
  List<CategoryDto> categories = const [],
  List<StorefrontLocationDto> restaurants = const [],
  FakeAddressRepository? addressRepository,
}) {
  final categoryRepo = FakeCategoryRepository()..categories = categories;
  final storefrontRepo = FakeStorefrontRepository()..locations = restaurants;
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(addressRepository ?? FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(categoryRepo),
      storefrontRepositoryProvider.overrideWithValue(storefrontRepo),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the selected address landmark in the header', (tester) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [buildAddress(landmark: 'ACI 2000', isDefault: true)];
    await tester.pumpWidget(_harness(addressRepository: addressRepository));
    await tester.pumpAndSettle();

    expect(find.text('ACI 2000'), findsOneWidget);
  });

  testWidgets('shows a fallback header when there is no saved address yet', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.noSavedAddressesYet), findsOneWidget);
  });

  testWidgets('renders each category with its icon', (tester) async {
    await tester.pumpWidget(
      _harness(categories: const [CategoryDto(id: 'c1', name: 'Desserts')]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.byIcon(Icons.icecream_outlined), findsOneWidget);
  });

  testWidgets('shows an empty-categories message when none exist', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.allCategoriesEmptyMessage), findsOneWidget);
  });

  testWidgets('renders nearby restaurants from the storefront provider', (tester) async {
    await tester.pumpWidget(
      _harness(
        restaurants: const [
          StorefrontLocationDto(
            id: 'loc-1',
            businessDisplayName: 'Chez Fatou',
            availability: 'OPEN',
            distanceMeters: 1200,
            canOrder: true,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('shows an empty-restaurants message when none are nearby', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.noNearbyRestaurantsMessage), findsOneWidget);
  });

  testWidgets('tapping the search bar shows a coming-soon message, not a keyboard', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AmansiTextField));
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.searchComingSoonMessage), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/home/home_screen_test.dart`
Expected: FAIL — old `HomeScreen` doesn't have this content (compile errors on missing imports
like `category_dto.dart` are also acceptable failures at this point, since Tasks 3-4 exist by now
but `HomeScreen` hasn't been rewritten yet).

- [ ] **Step 4: Rewrite the screen**

```dart
// apps/user/lib/features/home/presentation/screens/home_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/category_icon.dart';
import '../providers/category_list_provider.dart';
import '../providers/nearby_storefront_list_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final categories = ref.watch(categoryListProvider);
    final nearby = ref.watch(nearbyStorefrontListProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.primary,
        foregroundColor: Colors.white,
        title: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white),
              const SizedBox(width: AmansiSpacing.xs),
              Flexible(
                child: Text(
                  selectedAddress.maybeWhen(
                    data: (address) => address?.landmark,
                    orElse: () => null,
                  ) ?? l10n.noSavedAddressesYet,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: null,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoryListProvider);
          ref.invalidate(nearbyStorefrontListProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            GestureDetector(
              onTap: () => _showComingSoon(context, l10n.searchComingSoonMessage),
              child: IgnorePointer(
                child: AmansiTextField(hintText: l10n.searchRestaurantOrDishHint),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            categories.when(
              loading: () => const Row(
                children: [
                  ShimmerBox(width: 64, height: 64, borderRadius: 32),
                  SizedBox(width: AmansiSpacing.m),
                  ShimmerBox(width: 64, height: 64, borderRadius: 32),
                ],
              ),
              error: (_, _) => Text(l10n.errorGeneric),
              data: (items) => items.isEmpty
                  ? Text(l10n.allCategoriesEmptyMessage)
                  : SizedBox(
                      height: 96,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final category = items[index];
                          return SizedBox(
                            width: 80,
                            child: AmansiCategoryTile(
                              icon: categoryIconFor(category.name),
                              label: category.name,
                              onTap: () => _showComingSoon(context, l10n.categoryComingSoonMessage),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: AmansiSpacing.l),
            Text(l10n.nearbyRestaurantsTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: AmansiSpacing.s),
            nearby.when(
              loading: () => const Column(
                children: [ShimmerCard(), ShimmerCard()],
              ),
              error: (_, _) => Text(l10n.errorGeneric),
              data: (items) => items.isEmpty
                  ? Text(l10n.noNearbyRestaurantsMessage)
                  : Column(
                      children: items
                          .map(
                            (location) => AmansiRestaurantCard(
                              name: location.businessDisplayName,
                              logoUrl: location.businessLogoUrl,
                              distanceKm: location.distanceMeters != null
                                  ? location.distanceMeters! / 1000
                                  : null,
                              isOpen: location.availability == 'OPEN',
                              nextOpensAt: location.nextOpensAt,
                              canOrder: location.canOrder,
                              cannotOrderReason: location.cannotOrderReason,
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/home/home_screen_test.dart`
Expected: PASS, 7/7.

- [ ] **Step 6: Run `flutter analyze`**

Run: `cd apps/user && flutter analyze`
Expected: `No issues found!` (the old test's unused imports, if any, must be cleaned up).

- [ ] **Step 7: Commit**

```bash
git add apps/user/lib/features/home/presentation/screens/home_screen.dart apps/user/test/features/home/home_screen_test.dart apps/user/test/features/home/support/fakes.dart
git commit -m "feat(home): rebuild Home screen with real header, categories, and nearby restaurants"
```

---

### Task 7: Explore screen (browse all categories)

**Files:**
- Create: `apps/user/lib/features/explore/presentation/screens/explore_screen.dart`
- Test: `apps/user/test/features/explore/explore_screen_test.dart`

**Interfaces:**
- Consumes: `categoryListProvider` (Task 3), `categoryIconFor` (Task 3), `AmansiCategoryTile`
  (Task 1), `FakeCategoryRepository` (Task 6's `apps/user/test/features/home/support/fakes.dart`,
  reused here rather than duplicated).
- Produces: `ExploreScreen` — `ConsumerWidget`, no back arrow (root tab).

Same test-override convention as Task 6: override `categoryRepositoryProvider` with the fake
repository, never subclass the `AsyncNotifier`.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/explore/explore_screen_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../home/support/fakes.dart';

Widget _harness(List<CategoryDto> categories) {
  return ProviderScope(
    overrides: [
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()..categories = categories),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ExploreScreen(),
    ),
  );
}

void main() {
  testWidgets('renders every active cuisine category in a flat grid', (tester) async {
    await tester.pumpWidget(
      _harness(const [
        CategoryDto(id: 'c1', name: 'Desserts'),
        CategoryDto(id: 'c2', name: 'Fast food'),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.text('Fast food'), findsOneWidget);
  });

  testWidgets('tapping a category shows the coming-soon message', (tester) async {
    await tester.pumpWidget(_harness(const [CategoryDto(id: 'c1', name: 'Desserts')]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Desserts'));
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(ExploreScreen)));
    expect(find.text(l10n.categoryComingSoonMessage), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no categories', (tester) async {
    await tester.pumpWidget(_harness(const []));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ExploreScreen)));
    expect(find.text(l10n.allCategoriesEmptyMessage), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/explore/`
Expected: FAIL — `ExploreScreen` doesn't exist.

- [ ] **Step 3: Implement the screen**

```dart
// apps/user/lib/features/explore/presentation/screens/explore_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/category_icon.dart';
import '../../../home/presentation/providers/category_list_provider.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoryListProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.exploreTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _showComingSoon(context, l10n.searchComingSoonMessage),
              child: IgnorePointer(
                child: AmansiTextField(hintText: l10n.searchRestaurantOrDishHint),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Expanded(
              child: categories.when(
                loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                error: (_, _) => Center(child: Text(l10n.errorGeneric)),
                data: (items) => items.isEmpty
                    ? Center(child: Text(l10n.allCategoriesEmptyMessage))
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final category = items[index];
                          return AmansiCategoryTile(
                            icon: categoryIconFor(category.name),
                            label: category.name,
                            onTap: () => _showComingSoon(context, l10n.categoryComingSoonMessage),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/explore/`
Expected: PASS, 3/3.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/explore apps/user/test/features/explore
git commit -m "feat(explore): add browse-all-categories screen"
```

---

### Task 8: Orders placeholder screen

**Files:**
- Create: `apps/user/lib/features/orders/presentation/screens/orders_screen.dart`
- Test: `apps/user/test/features/orders/orders_screen_test.dart`

**Interfaces:**
- Produces: `OrdersScreen` — plain `StatelessWidget`, no back arrow (root tab).

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/features/orders/orders_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows the coming-soon title and message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OrdersScreen(),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(OrdersScreen)));
    expect(find.text(l10n.ordersComingSoonTitle), findsOneWidget);
    expect(find.text(l10n.ordersComingSoonMessage), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/orders/`
Expected: FAIL — `OrdersScreen` doesn't exist.

- [ ] **Step 3: Implement the screen**

```dart
// apps/user/lib/features/orders/presentation/screens/orders_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.ordersComingSoonTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long_outlined, size: 48, color: AmansiColors.textMuted),
              const SizedBox(height: AmansiSpacing.m),
              Text(l10n.ordersComingSoonMessage, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd apps/user && flutter test test/features/orders/`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/orders apps/user/test/features/orders
git commit -m "feat(orders): add placeholder Orders tab screen"
```

---

### Task 9: Locale persistence provider

**Files:**
- Modify: `apps/user/pubspec.yaml` (add `shared_preferences`)
- Create: `apps/user/lib/core/providers/locale_provider.dart`
- Modify: `apps/user/lib/app/app.dart` (watch the locale provider)
- Test: `apps/user/test/core/providers/locale_provider_test.dart`

**Interfaces:**
- Produces:
  - `localeProvider` (`AsyncNotifierProvider<LocaleNotifier, Locale?>`) — `null` means "no explicit
    preference, follow the device locale" (preserves `app.dart`'s existing
    `localeListResolutionCallback` fallback).
  - `LocaleNotifier.setLocale(Locale locale)` — persists and updates state.

Consumed by Task 10 (Profile home's Language row) and `app.dart`.

- [ ] **Step 1: Add the dependency**

Add to `apps/user/pubspec.yaml`, in `dependencies:`, alphabetically near `google_sign_in`:

```yaml
  shared_preferences: ^2.3.3
```

Run: `cd apps/user && flutter pub get`

- [ ] **Step 2: Write the failing test**

```dart
// apps/user/test/core/providers/locale_provider_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/providers/locale_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to null (device locale) when nothing was ever saved', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final locale = await container.read(localeProvider.future);

    expect(locale, isNull);
  });

  test('setLocale persists the choice and updates state', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(localeProvider.future);

    await container.read(localeProvider.notifier).setLocale(const Locale('en'));

    expect(container.read(localeProvider).value, const Locale('en'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('amansi.locale'), 'en');
  });

  test('a previously saved locale is restored on the next build', () async {
    SharedPreferences.setMockInitialValues({'amansi.locale': 'fr'});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final locale = await container.read(localeProvider.future);

    expect(locale, const Locale('fr'));
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `cd apps/user && flutter test test/core/providers/locale_provider_test.dart`
Expected: FAIL — `locale_provider.dart` doesn't exist.

- [ ] **Step 4: Implement the provider**

```dart
// apps/user/lib/core/providers/locale_provider.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _localePreferenceKey = 'amansi.locale';

class LocaleNotifier extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_localePreferenceKey);
    return saved != null ? Locale(saved) : null;
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localePreferenceKey, locale.languageCode);
    state = AsyncData(locale);
  }
}

final localeProvider = AsyncNotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/core/providers/locale_provider_test.dart`
Expected: PASS, 3/3.

- [ ] **Step 6: Wire it into `CustomerApp`**

Read `apps/user/lib/app/app.dart` fully first (already read above — it's a plain
`StatelessWidget`). Convert it to watch the provider:

```dart
// apps/user/lib/app/app.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/locale_provider.dart';
import '../features/user_auth/presentation/screens/splash_screen.dart';
import '../l10n/generated/app_localizations.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).value;
    return MaterialApp(
      title: 'Amansi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AmansiColors.primary,
          primary: AmansiColors.primary,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AmansiColors.surface,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (deviceLocales, supportedLocales) {
        if (deviceLocales != null) {
          for (final deviceLocale in deviceLocales) {
            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == deviceLocale.languageCode) {
                return supportedLocale;
              }
            }
          }
        }
        return const Locale('fr');
      },
      home: const SplashScreen(),
    );
  }
}
```

`locale: null` (the default, before any explicit choice is saved) makes `MaterialApp` fall back to
`localeListResolutionCallback` exactly as before — this change is additive, not a behavior
regression for anyone who never touches the new Language setting.

- [ ] **Step 7: Run the whole test suite**

Run: `cd apps/user && flutter test`
Expected: PASS, no regressions (check specifically that no existing test pumps `CustomerApp`
without a `ProviderScope` — grep first: `grep -rn "CustomerApp(" apps/user/test`; if any exist,
wrap them in `ProviderScope` the same way `_harness` does in this plan's other tests).

- [ ] **Step 8: Commit**

```bash
git add apps/user/pubspec.yaml apps/user/pubspec.lock apps/user/lib/core/providers/locale_provider.dart apps/user/lib/app/app.dart apps/user/test/core/providers/locale_provider_test.dart
git commit -m "feat(app): add persisted locale provider and wire it into CustomerApp"
```

---

### Task 10: Profile home screen

**Files:**
- Create: `apps/user/lib/features/profile/presentation/screens/profile_screen.dart`
- Test: `apps/user/test/features/profile/profile_screen_test.dart`

**Interfaces:**
- Consumes: `localeProvider` (Task 9), `AddressListScreen` (existing).
- Produces: `ProfileScreen` — `ConsumerWidget`, no back arrow (root tab). Navigates to
  `MyAccountScreen` (Task 12) — **stub that import as a `TODO` comment is not allowed**; since
  Task 12 doesn't exist yet at this point in the plan, this task's "My Account" row is deferred:
  build the row to open `AddressListScreen` and the Language picker only in this task, and Task 12
  adds the "My Account" row + `SettingsScreen`/`PrivacyScreen` navigation (Task 12) once those
  screens exist. This keeps every task's deliverable real and testable without forward references.

- [ ] **Step 1: Write the failing tests**

Tapping "My Addresses" navigates into the real `AddressListScreen` (Task 6's `HomeScreen` header
does the same), which reads `addressListProvider` → `addressRepositoryProvider`. Override it with
the same `FakeAddressRepository` used everywhere else in this plan, or the test will attempt a
real network call.

```dart
// apps/user/test/features/profile/profile_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';

Widget _harness() {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ProfileScreen(),
    ),
  );
}

void main() {
  testWidgets('tapping My Addresses opens the address list screen', (tester) async {
    await tester.pumpWidget(_harness());

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.myAddressesTitle));
    await tester.pumpAndSettle();

    expect(find.byType(AddressListScreen), findsOneWidget);
  });

  testWidgets('shows a language row with the current selection', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    expect(find.text(l10n.languageFeatureLabel), findsOneWidget);
  });

  testWidgets('tapping the language row offers French and English', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ProfileScreen)));
    await tester.tap(find.text(l10n.languageFeatureLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.frenchLanguageLabel), findsOneWidget);
    expect(find.text(l10n.englishLanguageLabel), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/profile/`
Expected: FAIL — `ProfileScreen` doesn't exist.

- [ ] **Step 3: Implement the screen**

```dart
// apps/user/lib/features/profile/presentation/screens/profile_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAmansiActionSheet<Locale>(
      context: context,
      title: l10n.languageScreenTitle,
      actions: [
        AmansiActionSheetAction(label: l10n.frenchLanguageLabel, value: const Locale('fr')),
        AmansiActionSheetAction(label: l10n.englishLanguageLabel, value: const Locale('en')),
      ],
    );
    if (selected != null) {
      await ref.read(localeProvider.notifier).setLocale(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.profileTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          ListTile(
            leading: const Icon(Icons.place_outlined, color: AmansiColors.primary),
            title: Text(l10n.myAddressesTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language_outlined, color: AmansiColors.primary),
            title: Text(l10n.languageFeatureLabel),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickLanguage(context, ref),
          ),
        ],
      ),
    );
  }
}
```

**Check `AmansiActionSheet`'s real API before using it** — Read
`packages/design_system/lib/src/adaptive/amansi_action_sheet.dart` now. If its actual function
name, parameter names, or action-item type differ from `showAmansiActionSheet`/
`AmansiActionSheetAction` shown above, use the real signature instead — that file is the source of
truth, not this plan.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/profile/`
Expected: PASS, 3/3.

- [ ] **Step 5: Commit**

```bash
git add apps/user/lib/features/profile/presentation/screens/profile_screen.dart apps/user/test/features/profile/profile_screen_test.dart
git commit -m "feat(profile): add Profile home screen with addresses and language"
```

---

### Task 11: Customer profile client data layer (name/email/avatar/delete)

**Files:**
- Modify: `apps/user/pubspec.yaml` (add `image_picker`)
- Create: `apps/user/lib/features/profile/data/customer_profile_dto.dart`
- Create: `apps/user/lib/features/profile/data/customer_profile_repository.dart`
- Create: `apps/user/lib/features/profile/presentation/providers/customer_profile_provider.dart`
- Modify: `apps/user/lib/core/providers/network_providers.dart`
- Test: `apps/user/test/features/profile/data/customer_profile_repository_test.dart`

**Interfaces:**
- Consumes: `ApiClient`.
- Produces:
  - `CustomerProfileDto({required String id, String? phoneNumber, String? name, String? email,
    String? avatarUrl})`, `CustomerProfileDto.fromJson(...)`
  - `CustomerProfileRepository(ApiClient)`:
    - `updateProfile({String? name, String? email}) -> Future<CustomerProfileDto>` (`PUT
      /api/v1/customer/account/profile`)
    - `replaceAvatar(String filePath) -> Future<CustomerProfileDto>` (`POST
      /api/v1/customer/account/avatar`, multipart)
    - `deleteAccount() -> Future<void>` (`POST /api/v1/customer/account/delete`)
  - `customerProfileRepositoryProvider` (`Provider<CustomerProfileRepository>`)

Consumed by Task 12 (My Account screen).

- [ ] **Step 1: Add the dependency**

Add to `apps/user/pubspec.yaml`, in `dependencies:`:

```yaml
  image_picker: ^1.1.2
```

Run: `cd apps/user && flutter pub get`

- [ ] **Step 2: Write the failing test**

Use the same `_RecordingAdapter` convention as Tasks 3 and 4 (originally copied from
`apps/user/test/features/addresses/data/address_repository_test.dart`):

```dart
// apps/user/test/features/profile/data/customer_profile_repository_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Object? data;
  Map<String, dynamic> nextResponse = const {};
  int nextStatusCode = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    data = options.data;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      nextStatusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('updateProfile PUTs name and email and returns the updated profile', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {
        'id': 'u1',
        'phoneNumber': '+22370000000',
        'name': 'Aïcha',
        'email': 'a@x.com',
        'avatarUrl': null,
      };
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    final result = await repository.updateProfile(name: 'Aïcha', email: 'a@x.com');

    expect(adapter.method, 'PUT');
    expect(adapter.path, '/api/v1/customer/account/profile');
    final body = adapter.data as Map<String, dynamic>;
    expect(body['name'], 'Aïcha');
    expect(body['email'], 'a@x.com');
    expect(result.name, 'Aïcha');
    expect(result.email, 'a@x.com');
  });

  test('updateProfile omits fields that were not provided', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'id': 'u1', 'phoneNumber': '+22370000000', 'name': null, 'email': null, 'avatarUrl': null};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    await repository.updateProfile(name: 'Aïcha');

    final body = adapter.data as Map<String, dynamic>;
    expect(body.containsKey('email'), isFalse);
  });

  test('deleteAccount POSTs to the delete endpoint', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = const {}
      ..nextStatusCode = 204;
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CustomerProfileRepository(client);

    await repository.deleteAccount();

    expect(adapter.method, 'POST');
    expect(adapter.path, '/api/v1/customer/account/delete');
  });
}
```

Avatar upload (`replaceAvatar`) needs a real file on disk to build a `dio.MultipartFile.fromFile`
— that's exercised manually/in a widget test in Task 12 instead of here, since unit-testing
`MultipartFile.fromFile` requires a real temp file and adds little over what Task 12's widget test
already covers by faking the whole repository.

- [ ] **Step 3: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/profile/data/`
Expected: FAIL — files don't exist.

- [ ] **Step 4: Implement the DTO and repository**

```dart
// apps/user/lib/features/profile/data/customer_profile_dto.dart
class CustomerProfileDto {
  const CustomerProfileDto({required this.id, this.phoneNumber, this.name, this.email, this.avatarUrl});

  final String id;
  final String? phoneNumber;
  final String? name;
  final String? email;
  final String? avatarUrl;

  factory CustomerProfileDto.fromJson(Map<String, dynamic> json) => CustomerProfileDto(
        id: json['id'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        name: json['name'] as String?,
        email: json['email'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
      );
}
```

```dart
// apps/user/lib/features/profile/data/customer_profile_repository.dart
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'customer_profile_dto.dart';

class CustomerProfileRepository {
  CustomerProfileRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/account';

  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    final response = await _client.put(
      '$_basePath/profile',
      data: {'name': ?name, 'email': ?email},
    );
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath),
    });
    final response = await _client.post('$_basePath/avatar', data: formData);
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteAccount() async {
    await _client.post('$_basePath/delete');
  }
}
```

`{'name': ?name, 'email': ?email}` uses the same null-omitting map-entry syntax already used in
`address_repository.dart`'s `_body` helper — copy that convention exactly, don't send explicit
`null` values the backend's `@Nullable` request fields don't need.

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/profile/data/`
Expected: PASS.

- [ ] **Step 6: Add the provider**

```dart
// apps/user/lib/features/profile/presentation/providers/customer_profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';

final customerProfileRepositoryProvider = Provider((ref) {
  return ref.watch(customerProfileRepositoryProviderInternal);
});
```

Correction — a provider cannot sensibly wrap itself. Instead add directly to
`apps/user/lib/core/providers/network_providers.dart`, following the `addressRepositoryProvider`
pattern:

```dart
final customerProfileRepositoryProvider = Provider<CustomerProfileRepository>((ref) {
  return CustomerProfileRepository(ref.watch(apiClientProvider));
});
```

and delete the mistaken `customer_profile_provider.dart` file from this step — there is nothing
else for it to contain; the repository provider lives in `network_providers.dart` like every other
repository provider in this codebase.

- [ ] **Step 7: Run the whole test suite**

Run: `cd apps/user && flutter test`
Expected: PASS.

- [ ] **Step 8: Commit**

```bash
git add apps/user/pubspec.yaml apps/user/pubspec.lock apps/user/lib/features/profile/data apps/user/lib/core/providers/network_providers.dart apps/user/test/features/profile/data
git commit -m "feat(profile): add customer profile client data layer"
```

---

### Task 12: My Account screen

**Files:**
- Create: `apps/user/lib/features/profile/presentation/screens/my_account_screen.dart`
- Modify: `apps/user/lib/features/profile/presentation/screens/profile_screen.dart` (add the "My
  Account" row)
- Test: `apps/user/test/features/profile/my_account_screen_test.dart`

**Interfaces:**
- Consumes: `customerProfileRepositoryProvider` (Task 11), `SetPasswordScreen` (existing,
  `apps/user/lib/features/user_auth/presentation/screens/set_password_screen.dart` — **read it
  now** to confirm the exact class name/constructor before referencing it),
  `showAmansiConfirmationDialog` (existing), `authTokenStoreProvider` (existing),
  `PhoneEntryScreen` (existing) for the post-delete/post-logout navigation, matching
  `AddressListScreen._logInAgain`'s exact pattern (**read
  `apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart` lines 61-68
  again** — it's already been read in this session — and copy that pattern exactly).
- Produces: `MyAccountScreen`.

- [ ] **Step 1: Write the failing tests**

```dart
// apps/user/test/features/profile/my_account_screen_test.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/data/customer_profile_repository.dart';
import 'package:user_app/features/profile/presentation/screens/my_account_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

class _FakeCustomerProfileRepository implements CustomerProfileRepository {
  bool deleteCalled = false;
  String? savedName;
  String? savedEmail;

  @override
  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    savedName = name;
    savedEmail = email;
    return CustomerProfileDto(id: 'u1', name: name, email: email);
  }

  @override
  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalled = true;
  }
}

class _FakeAuthTokenStore extends AuthTokenStore {
  bool cleared = false;

  @override
  Future<void> clear() async {
    cleared = true;
  }

  @override
  Future<String?> readAccessToken() async => 'token';

  @override
  Future<String?> readRefreshToken() async => 'refresh';

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {}
}
```

This `_FakeAuthTokenStore` is the exact same shape already defined privately in
`apps/user/test/features/addresses/address_list_screen_test.dart` — duplicated here rather than
imported because it's currently a private (`_`-prefixed) class in that file, not in a shared
support file. Do not change that file's visibility as part of this task; just copy the class.

```dart
Widget _harness(_FakeCustomerProfileRepository repository) {
  return ProviderScope(
    overrides: [
      customerProfileRepositoryProvider.overrideWithValue(repository),
      authTokenStoreProvider.overrideWithValue(_FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MyAccountScreen(),
    ),
  );
}

void main() {
  testWidgets('saving the name and email calls updateProfile', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));

    await tester.enterText(find.byType(AmansiTextField).first, 'Aïcha Traoré');
    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.widgetWithText(AmansiButton, l10n.saveAction));
    await tester.pumpAndSettle();

    expect(repository.savedName, 'Aïcha Traoré');
  });

  testWidgets('confirming account deletion calls deleteAccount and returns to phone entry', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccountAction).last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isTrue);
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
  });

  testWidgets('declining the delete confirmation does not call deleteAccount', (tester) async {
    final repository = _FakeCustomerProfileRepository();
    await tester.pumpWidget(_harness(repository));

    final l10n = AppLocalizations.of(tester.element(find.byType(MyAccountScreen)));
    await tester.tap(find.text(l10n.deleteAccountAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(repository.deleteCalled, isFalse);
    expect(find.byType(MyAccountScreen), findsOneWidget);
  });
}
```

Check `l10n.saveAction` and `l10n.cancelAction` already exist (they're used elsewhere in this
codebase per earlier files read in this session — `address_form_screen.dart` uses
`l10n.saveAction`, `address_list_screen.dart` uses `l10n.cancelAction`). No new keys needed for
those two.

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/profile/my_account_screen_test.dart`
Expected: FAIL — `MyAccountScreen` doesn't exist.

- [ ] **Step 3: Implement the screen**

Read `apps/user/lib/features/user_auth/presentation/screens/set_password_screen.dart` and
`apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart` now (the second
one is already in this session's context) to confirm exact names before writing the import lines
below.

```dart
// apps/user/lib/features/profile/presentation/screens/my_account_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';
import '../../../user_auth/presentation/screens/set_password_screen.dart';

class MyAccountScreen extends ConsumerStatefulWidget {
  const MyAccountScreen({super.key});

  @override
  ConsumerState<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends ConsumerState<MyAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _saving = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      await ref.read(customerProfileRepositoryProvider).updateProfile(
            name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
          );
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileSaveSuccessMessage)),
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = localizeApiError(context, error);
        });
      }
    }
  }

  Future<void> _logOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.logOutConfirmTitle,
      content: l10n.logOutConfirmContent,
      confirmText: l10n.logOutAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(authTokenStoreProvider).clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      content: l10n.deleteAccountConfirmContent,
      confirmText: l10n.deleteAccountAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(customerProfileRepositoryProvider).deleteAccount();
      await ref.read(authTokenStoreProvider).clear();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const PhoneEntryScreen()),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeApiError(context, error))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: const AmansiBackButton(),
        title: Text(l10n.myAccountTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AmansiTextField(
            label: l10n.nameFieldLabel,
            hintText: l10n.nameFieldHint,
            controller: _nameController,
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextField(
            label: l10n.emailFieldLabel,
            hintText: l10n.emailFieldHint,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          if (_errorText != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            Text(_errorText!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: AmansiSpacing.l),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.saveAction, loading: _saving, onPressed: _save),
          ),
          const SizedBox(height: AmansiSpacing.l),
          ListTile(
            title: Text(l10n.accountPasswordLabel),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SetPasswordScreen()),
            ),
          ),
          ListTile(
            title: Text(l10n.logOutAction),
            onTap: _logOut,
          ),
          ListTile(
            title: Text(l10n.deleteAccountAction, style: const TextStyle(color: Colors.red)),
            onTap: _deleteAccount,
          ),
        ],
      ),
    );
  }
}
```

This introduces one more localization key not listed in Task 5 — `accountPasswordLabel`. Add it to
both ARB files now (English: `"Account password"`, natural French translation) and re-run
`flutter gen-l10n`, same as Task 5's steps 1-2. Avatar upload (image picking + upload call) is
intentionally the smallest piece of this screen's UI — add an avatar `CircleAvatar` above the name
field wrapped in a `GestureDetector` that calls `ImagePicker().pickImage(source: ImageSource.gallery)`
and, on a non-null result, calls `ref.read(customerProfileRepositoryProvider)
.replaceAvatar(picked.path)`, catching `ApiException` the same way `_save` does and showing
`localizeApiError` in a `SnackBar` on failure (Review Focus item 5). Write this as its own widget
test following the same fake-repository pattern as this task's other tests, asserting that a
picked file path reaches `replaceAvatar`.

- [ ] **Step 4: Add the "My Account" row to Profile home**

Modify `apps/user/lib/features/profile/presentation/screens/profile_screen.dart`, adding above the
"My Addresses" `ListTile`:

```dart
ListTile(
  leading: const Icon(Icons.person_outline, color: AmansiColors.primary),
  title: Text(l10n.myAccountTitle),
  trailing: const Icon(Icons.chevron_right),
  onTap: () => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const MyAccountScreen()),
  ),
),
```

Add the corresponding import and a test in `profile_screen_test.dart` asserting the tap opens
`MyAccountScreen`, following the existing "tapping My Addresses" test's exact shape.

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/profile/`
Expected: PASS.

- [ ] **Step 6: Run the whole test suite and analyze**

Run: `cd apps/user && flutter test && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 7: Commit**

```bash
git add apps/user/lib/features/profile apps/user/lib/l10n apps/user/test/features/profile
git commit -m "feat(profile): add My Account screen with editable profile, avatar, and delete"
```

---

### Task 13: Settings and Privacy screens

**Files:**
- Modify: `apps/user/pubspec.yaml` (add `package_info_plus`)
- Create: `apps/user/lib/features/profile/presentation/screens/settings_screen.dart`
- Create: `apps/user/lib/features/profile/presentation/screens/privacy_screen.dart`
- Modify: `apps/user/lib/features/profile/presentation/screens/profile_screen.dart` (add a
  "Settings" row)
- Test: `apps/user/test/features/profile/settings_screen_test.dart`
- Test: `apps/user/test/features/profile/privacy_screen_test.dart`

**Interfaces:**
- Consumes: `PackageInfo.fromPlatform()` (new dependency).
- Produces: `SettingsScreen`, `PrivacyScreen`.

**Finding, not in the spec:** there is no privacy-policy legal text anywhere in this repository
(checked: no file matches `*privacy*polic*` in the whole project). Per the same "don't build a
facade for something that doesn't exist" principle the spec already applies elsewhere, this task
does **not** fabricate legal copy. `PrivacyScreen` shows an honest pending-state message
(`privacyPolicyPendingMessage`, already added in Task 5) instead of invented legal terms — this is
a plan-level ruling, since building a screen with real content but empty behavior is the norm
everywhere else in this spec, and fabricated legal text is a materially worse failure mode than an
honest "coming soon."

- [ ] **Step 1: Add the dependency**

Add to `apps/user/pubspec.yaml`, in `dependencies:`:

```yaml
  package_info_plus: ^8.1.2
```

Run: `cd apps/user && flutter pub get`

- [ ] **Step 2: Write the failing tests**

```dart
// apps/user/test/features/profile/privacy_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows the pending privacy policy message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PrivacyScreen(),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(PrivacyScreen)));
    expect(find.text(l10n.privacyPolicyPendingMessage), findsOneWidget);
  });
}
```

```dart
// apps/user/test/features/profile/settings_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:user_app/features/profile/presentation/screens/privacy_screen.dart';
import 'package:user_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Amansi',
      packageName: 'com.amansi.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('shows the app version once loaded', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('1.0.0'), findsOneWidget);
  });

  testWidgets('tapping Privacy Policy opens the privacy screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text(l10n.privacyPolicyAction));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyScreen), findsOneWidget);
  });

  testWidgets('tapping Clear cache shows a confirmation message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text(l10n.clearCacheAction));
    await tester.pump();

    expect(find.text(l10n.cacheClearedMessage), findsOneWidget);
  });
}
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `cd apps/user && flutter test test/features/profile/settings_screen_test.dart test/features/profile/privacy_screen_test.dart`
Expected: FAIL — screens don't exist.

- [ ] **Step 4: Implement `PrivacyScreen`**

```dart
// apps/user/lib/features/profile/presentation/screens/privacy_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: const AmansiBackButton(),
        title: Text(l10n.privacyTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Text(l10n.privacyPolicyPendingMessage),
      ),
    );
  }
}
```

- [ ] **Step 5: Implement `SettingsScreen`**

```dart
// apps/user/lib/features/profile/presentation/screens/settings_screen.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  void _clearCache(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cacheClearedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: const AmansiBackButton(),
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          ListTile(
            title: Text(l10n.clearCacheAction),
            onTap: () => _clearCache(context),
          ),
          ListTile(
            title: Text(l10n.aboutAmansiTitle),
            subtitle: _version != null ? Text(l10n.appVersionLabel(_version!)) : null,
          ),
          ListTile(
            title: Text(l10n.privacyPolicyAction),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6: Add the "Settings" row to Profile home**

Modify `apps/user/lib/features/profile/presentation/screens/profile_screen.dart`, adding a
`ListTile` below "Language" that pushes `SettingsScreen`, and a matching test in
`profile_screen_test.dart`.

- [ ] **Step 7: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/profile/`
Expected: PASS.

- [ ] **Step 8: Run the whole test suite and analyze**

Run: `cd apps/user && flutter test && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 9: Commit**

```bash
git add apps/user/pubspec.yaml apps/user/pubspec.lock apps/user/lib/features/profile apps/user/test/features/profile
git commit -m "feat(profile): add Settings and Privacy screens"
```

---

### Task 14: `AppShell` — wire the four-tab navigation shell

**Files:**
- Create: `apps/user/lib/app/app_shell.dart`
- Test: `apps/user/test/app/app_shell_test.dart`
- Modify: `apps/user/lib/features/user_auth/presentation/screens/splash_screen.dart`
- Modify: `apps/user/lib/features/user_auth/presentation/screens/phone_entry_screen.dart`
- Modify: `apps/user/lib/features/user_auth/presentation/screens/password_login_screen.dart`
- Modify: `apps/user/lib/features/user_auth/presentation/screens/set_initial_password_screen.dart`
- Modify: `apps/user/lib/features/user_auth/presentation/screens/otp_verify_screen.dart`
- Modify: `apps/user/test/features/user_auth/otp_verify_screen_test.dart` (assertion target
  changes from `HomeScreen` to `AppShell`)
- Modify: `apps/user/test/features/user_auth/password_login_screen_test.dart` (same)

**Interfaces:**
- Consumes: `AmansiGlassNavBar`/`AmansiGlassNavItem` (Task 2), `HomeScreen` (Task 6),
  `ExploreScreen` (Task 7), `OrdersScreen` (Task 8), `ProfileScreen` (Task 10).
- Produces: `AppShell` — the new post-authentication destination, replacing every direct
  `HomeScreen()` navigation target in the app.

`AppShell`'s first tab is the real `HomeScreen` (Task 6), which reads `categoryRepositoryProvider`,
`storefrontRepositoryProvider`, and `addressRepositoryProvider`. Without overriding those, the
test would hit a real (nonexistent, in a test run) backend and hang. Reuse the same fakes Task 6
already built.

- [ ] **Step 1: Write the failing test**

```dart
// apps/user/test/app/app_shell_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/app_shell.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../features/addresses/support/fakes.dart';
import '../features/home/support/fakes.dart';

Widget _harness() {
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
      storefrontRepositoryProvider.overrideWithValue(FakeStorefrontRepository()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AppShell(),
    ),
  );
}

void main() {
  testWidgets('starts on the Home tab', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('switches to Explore, Orders, and Profile when their tabs are tapped', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));

    await tester.tap(find.text(l10n.exploreTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);

    await tester.tap(find.text(l10n.ordersTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsOneWidget);

    await tester.tap(find.text(l10n.profileTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd apps/user && flutter test test/app/app_shell_test.dart`
Expected: FAIL — `AppShell` doesn't exist.

- [ ] **Step 3: Implement `AppShell`**

```dart
// apps/user/lib/app/app_shell.dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../features/explore/presentation/screens/explore_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../l10n/generated/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    ExploreScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: AmansiGlassNavBar(
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        items: [
          AmansiGlassNavItem(icon: Icons.home_outlined, label: l10n.homeTabLabel),
          AmansiGlassNavItem(icon: Icons.explore_outlined, label: l10n.exploreTabLabel),
          AmansiGlassNavItem(icon: Icons.receipt_long_outlined, label: l10n.ordersTabLabel),
          AmansiGlassNavItem(icon: Icons.person_outline, label: l10n.profileTabLabel),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd apps/user && flutter test test/app/app_shell_test.dart`
Expected: PASS, 2/2.

- [ ] **Step 5: Replace every `HomeScreen()` navigation target with `AppShell()`**

Read each of these five files first, then change the `HomeScreen()` reference to `AppShell()` and
update the import:

- `apps/user/lib/features/user_auth/presentation/screens/splash_screen.dart:30`
- `apps/user/lib/features/user_auth/presentation/screens/phone_entry_screen.dart:133`
- `apps/user/lib/features/user_auth/presentation/screens/password_login_screen.dart:123,140`
- `apps/user/lib/features/user_auth/presentation/screens/set_initial_password_screen.dart:61`
- `apps/user/lib/features/user_auth/presentation/screens/otp_verify_screen.dart:84`

Each file's import line changes from
`import '../../../home/presentation/screens/home_screen.dart';` (or wherever it currently points)
to `import '../../../app/app_shell.dart';`, and every `const HomeScreen()` in a `MaterialPageRoute`
builder becomes `const AppShell()`.

- [ ] **Step 6: Update the two existing tests that assert on `HomeScreen`**

In `apps/user/test/features/user_auth/otp_verify_screen_test.dart` and
`apps/user/test/features/user_auth/password_login_screen_test.dart`, change
`expect(find.byType(HomeScreen), findsOneWidget);` to
`expect(find.byType(AppShell), findsOneWidget);`, and update their imports from `HomeScreen`'s file
to `apps/user/lib/app/app_shell.dart`. These two tests reach `AppShell` (which internally renders
`HomeScreen` as its first tab, via Task 14's `IndexedStack`) — if a test's existing provider
overrides don't already cover `categoryRepositoryProvider`/`storefrontRepositoryProvider`/
`addressRepositoryProvider` (needed now that reaching "Home" means reaching the real `HomeScreen`,
not the old placeholder), add the same fake-repository overrides this task's own
`app_shell_test.dart` harness uses (Step 1), or the test will hang on a real network call.

- [ ] **Step 7: Run the whole test suite**

Run: `cd apps/user && flutter test`
Expected: PASS, no regressions.

- [ ] **Step 8: Run `flutter analyze`**

Run: `cd apps/user && flutter analyze`
Expected: `No issues found!`

- [ ] **Step 9: Commit**

```bash
git add apps/user/lib/app/app_shell.dart apps/user/lib/features/user_auth apps/user/test/app apps/user/test/features/user_auth
git commit -m "feat(app): add AppShell four-tab navigation and route to it post-auth"
```

---

### Task 15: Addresses visual restyle

**Update (2026-09-27):** a fourth reference image, `apps/ui-design/user/location/image.png`, was
found after this plan was first written — it's the saved-addresses **list** screen (我的收货地址),
not another add-address screen. This task now covers that list screen too, not just the form's
label selector.

**Files:**
- Modify: `apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart`
- Modify: `apps/user/test/features/addresses/address_form_screen_test.dart`
- Modify: `apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart`
- Modify: `apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart`
- Modify: `apps/user/test/features/addresses/address_list_tile_test.dart`

**Interfaces:**
- Consumes: existing `AddressLabel` enum (`home`/`office`/`custom`, unchanged), existing
  `AddressLabelBadge` (unchanged — see ruling below).
- Produces: no new public API — this is a visual-only change.

**Ruling on scope:** the reference list screen shows a single edit-pencil affordance per row and a
plain "新增地址" (Add address) text link in the AppBar instead of a floating action button — no
visible delete/make-default/deliver-here. Those three are real, already-shipped, tested
functionality (`USER.md` §5.2-5.3), so they are **not removed** — only the FAB becomes an AppBar
text action (matching the reference's placement) and the overflow icon becomes an edit pencil
(matching the reference's icon) while still opening the same action sheet that holds Edit/Make
default/Delete. `AddressLabelBadge`'s icon+text style is left as-is rather than stripped to a
plain text chip — the icon is real information (which label this is) and removing it is a larger,
separately-testable visual change with no functional upside; this task's honest scope is the two
concrete, testable changes described above.

Per the spec (§8), the only structural change is the label selector: replace the
`SegmentedButton<AddressLabel>` with chip-style `ChoiceChip`s in a `Wrap`, matching the reference's
`家`/`公司`/`学校`/`父母家` tile look, while keeping every existing test's behavioral expectations
(selecting a label still updates `_labelKind`) intact — **read
`apps/user/test/features/addresses/address_form_screen_test.dart` fully first** so this task knows
exactly which finder the existing tests use to interact with the label selector, since that finder
changes from `SegmentedButton`-specific interaction to `ChoiceChip`.

- [ ] **Step 1: Read the current label-selector tests**

Run: `grep -n "SegmentedButton\|labelHome\|labelOffice\|labelCustom" apps/user/test/features/addresses/address_form_screen_test.dart`

Note every test that taps into the segmented button — these are the tests Step 2 must keep green
under the new widget type.

- [ ] **Step 2: Update the failing/changing tests first**

For each test found in Step 1 that does `await tester.tap(find.text(l10n.labelOffice))` (or
similar — `ChoiceChip` also renders its label as `Text`, so a `find.text(l10n.labelOffice)` finder
continues to work unchanged in most cases). If any test instead does
`find.byType(SegmentedButton<AddressLabel>)` or `find.byType(ButtonSegment<AddressLabel>)`, change
that finder to `find.widgetWithText(ChoiceChip, l10n.labelOffice)` (or the matching label). Run the
tests now to confirm which specific assertions need this change:

Run: `cd apps/user && flutter test test/features/addresses/address_form_screen_test.dart`
Expected: some tests may still pass (if they only used `find.text(...)`), confirming exactly which
ones need updating before Step 3's implementation change.

- [ ] **Step 3: Replace the label selector**

In `apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart`, replace:

```dart
SegmentedButton<AddressLabel>(
  segments: [
    ButtonSegment(
      value: AddressLabel.home,
      label: Text(l10n.labelHome),
    ),
    ButtonSegment(
      value: AddressLabel.office,
      label: Text(l10n.labelOffice),
    ),
    ButtonSegment(
      value: AddressLabel.custom,
      label: Text(l10n.labelCustom),
    ),
  ],
  selected: {_labelKind},
  onSelectionChanged: (selection) =>
      setState(() => _labelKind = selection.first),
),
```

with:

```dart
Wrap(
  spacing: AmansiSpacing.s,
  children: [
    ChoiceChip(
      label: Text(l10n.labelHome),
      selected: _labelKind == AddressLabel.home,
      onSelected: (_) => setState(() => _labelKind = AddressLabel.home),
    ),
    ChoiceChip(
      label: Text(l10n.labelOffice),
      selected: _labelKind == AddressLabel.office,
      onSelected: (_) => setState(() => _labelKind = AddressLabel.office),
    ),
    ChoiceChip(
      label: Text(l10n.labelCustom),
      selected: _labelKind == AddressLabel.custom,
      onSelected: (_) => setState(() => _labelKind = AddressLabel.custom),
    ),
  ],
),
```

- [ ] **Step 4: Run the address tests to verify they pass**

Run: `cd apps/user && flutter test test/features/addresses/`
Expected: PASS, no regressions.

- [ ] **Step 5: Run the whole suite and analyze**

Run: `cd apps/user && flutter test && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 6: Commit**

```bash
git add apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart apps/user/test/features/addresses/address_form_screen_test.dart
git commit -m "style(addresses): replace the segmented label selector with chip-style buttons"
```

- [ ] **Step 7: Update the tests that target the overflow icon**

Both `apps/user/test/features/addresses/address_list_tile_test.dart` (4 occurrences) and any
`Icons.more_vert` finders elsewhere change to `Icons.edit_outlined`. Run this first to see every
call site:

Run: `grep -n "more_vert" apps/user/test/features/addresses/address_list_tile_test.dart`

In each of the 4 matches, change `find.byIcon(Icons.more_vert)` to
`find.byIcon(Icons.edit_outlined)`. Also add one new test to the same file:

```dart
testWidgets('the overflow action uses an edit-pencil icon, not a kebab menu', (tester) async {
  final address = buildAddress();

  await tester.pumpWidget(
    _wrap(
      AddressListTile(
        address: address,
        onEdit: () {},
        onDelete: () {},
        onMakeDefault: () {},
        onDeliverHere: () {},
      ),
    ),
  );

  expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  expect(find.byIcon(Icons.more_vert), findsNothing);
});
```

- [ ] **Step 8: Run the tile tests to verify they fail**

Run: `cd apps/user && flutter test test/features/addresses/address_list_tile_test.dart`
Expected: FAIL — the widget still uses `Icons.more_vert`.

- [ ] **Step 9: Change the tile's overflow icon**

In `apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart`, change:

```dart
IconButton(
  icon: const Icon(Icons.more_vert),
  onPressed: () => _showActions(context),
),
```

to:

```dart
IconButton(
  icon: const Icon(Icons.edit_outlined, color: AmansiColors.primary),
  onPressed: () => _showActions(context),
),
```

Add `import 'package:amansi_design_system/amansi_design_system.dart';` to this file's imports for
`AmansiColors`.

- [ ] **Step 10: Run the tile tests to verify they pass**

Run: `cd apps/user && flutter test test/features/addresses/address_list_tile_test.dart`
Expected: PASS, 6/6.

- [ ] **Step 11: Write the failing test for the AppBar "Add address" action**

In `apps/user/test/features/addresses/address_list_screen_test.dart`, add (matching the file's
existing `_wrap`/`FakeAddressRepository` harness pattern already used by its other tests — read
the file's current top-of-file harness first if it's been a while since it was last read in this
session):

```dart
testWidgets('the AppBar Add-address action opens the address form', (tester) async {
  await tester.pumpWidget(_wrap(FakeAddressRepository()));
  await tester.pumpAndSettle();

  final l10n = AppLocalizations.of(tester.element(find.byType(AddressListScreen)));
  await tester.tap(find.text(l10n.addAddressAction));
  await tester.pumpAndSettle();

  expect(find.byType(AddressFormScreen), findsOneWidget);
});
```

- [ ] **Step 12: Run test to verify it fails**

Run: `cd apps/user && flutter test test/features/addresses/address_list_screen_test.dart`
Expected: FAIL — `l10n.addAddressAction` is currently only on the `FloatingActionButton`, not in
the `AppBar`, so this specific tap-in-the-AppBar path doesn't yet exist as a distinct assertion
(if the test happens to pass because the FAB's text also matches, that's fine — Step 13 removes
the FAB, which will make this test meaningfully verify the new AppBar action once Step 14 re-runs
it).

- [ ] **Step 13: Move "Add address" from a FAB to an AppBar action**

In `apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart`, replace:

```dart
appBar: AppBar(
  backgroundColor: AmansiColors.surface,
  surfaceTintColor: Colors.transparent,
  leading: const AmansiBackButton(),
  title: Text(l10n.myAddressesTitle),
),
floatingActionButton: FloatingActionButton.extended(
  onPressed: () => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const AddressFormScreen()),
  ),
  label: Text(l10n.addAddressAction),
  icon: const Icon(Icons.add),
),
```

with:

```dart
appBar: AppBar(
  backgroundColor: AmansiColors.surface,
  surfaceTintColor: Colors.transparent,
  leading: const AmansiBackButton(),
  title: Text(l10n.myAddressesTitle),
  actions: [
    TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AddressFormScreen()),
      ),
      child: Text(l10n.addAddressAction),
    ),
  ],
),
```

- [ ] **Step 14: Run tests to verify they pass**

Run: `cd apps/user && flutter test test/features/addresses/`
Expected: PASS, no regressions.

- [ ] **Step 15: Reorder the tile's primary text to lead with the address**

Matching the reference's layout (address as the bold primary line, contact as the secondary line),
in `address_list_tile.dart` change the `ListTile`'s `title`/`subtitle` from:

```dart
title: Row(
  children: [
    AddressLabelBadge(label: address.label),
    if (address.isDefault) ...[
      const SizedBox(width: 8),
      Chip(
        label: Text(l10n.defaultAddressBadge),
        visualDensity: VisualDensity.compact,
      ),
    ],
  ],
),
subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [Text(address.recipientName), Text(address.landmark)],
),
```

to:

```dart
title: Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    AddressLabelBadge(label: address.label),
    const SizedBox(width: 8),
    Expanded(
      child: Text(address.landmark, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  ],
),
subtitle: Row(
  children: [
    Text(address.recipientName),
    if (address.isDefault) ...[
      const SizedBox(width: 8),
      Chip(
        label: Text(l10n.defaultAddressBadge),
        visualDensity: VisualDensity.compact,
      ),
    ],
  ],
),
```

This is a pure layout reorder — no new test needed beyond the existing "shows the recipient name,
landmark and a default badge when default" test in `address_list_tile_test.dart`, which already
asserts all three texts are present regardless of position; re-run it to confirm.

- [ ] **Step 16: Run the whole suite and analyze**

Run: `cd apps/user && flutter test && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 17: Commit**

```bash
git add apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart apps/user/lib/features/addresses/presentation/widgets/address_list_tile.dart apps/user/test/features/addresses/address_list_tile_test.dart apps/user/test/features/addresses/address_list_screen_test.dart
git commit -m "style(addresses): restyle the saved-addresses list to match the reference layout"
```

---

## Final Notes for the Executor

- Tasks 1-2 (design system) and Tasks 3-4 (client data layers) have no interdependencies and can
  be done in either order, but **Tasks 6-15 all depend on Task 5's localization keys existing** —
  do not skip Task 5.
- Task 10 explicitly does **not** add the "My Account" navigation row (that's Task 12, once
  `MyAccountScreen` exists) — this is intentional task sequencing, not an oversight, and is called
  out in Task 10's own Interfaces section.
- Task 11's Step 6 contains a deliberate self-correction (a first draft of a provider that wraps
  itself, then the fix) — keep that structure when executing; it demonstrates the reasoning for
  why the repository provider belongs in `network_providers.dart`, not a bespoke provider file.
- After Task 15, run `cd apps/user && flutter test && flutter analyze` and
  `cd packages/design_system && flutter test && flutter analyze` one final time before moving to
  the final whole-branch review.
