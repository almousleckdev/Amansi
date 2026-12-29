import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/features/explore/presentation/widgets/explore_banner_button.dart';
import 'package:user_app/features/explore/presentation/widgets/explore_photo_wall.dart';
import 'package:user_app/features/explore/presentation/widgets/explore_ranking.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../home/support/fakes.dart';
import '../restaurant/support/fakes.dart';

Widget _harness(FakeStorefrontRepository repository, {TargetPlatform platform = TargetPlatform.android}) {
  return ProviderScope(
    overrides: [
      storefrontRepositoryProvider.overrideWithValue(repository),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
    ],
    child: MaterialApp(
      theme: ThemeData(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ExploreScreen(),
    ),
  );
}

List<StorefrontLocationDto> _three() => [
  buildLocation(
    id: 'a',
  ).copyForTest(name: 'Chez Fatou', rating: const RatingSummaryDto(average: 4.8, count: 40), acceptsBookings: true),
  buildLocation(id: 'b').copyForTest(name: 'Le Baobab', availability: 'CLOSED', acceptsBookings: false),
  buildLocation(
    id: 'c',
  ).copyForTest(name: 'Café Bamako', rating: const RatingSummaryDto(average: 3.5, count: 8), acceptsBookings: false),
];

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(ExploreScreen)));

extension on StorefrontLocationDto {
  StorefrontLocationDto copyForTest({
    String? name,
    String? availability,
    RatingSummaryDto? rating,
    bool? acceptsBookings,
  }) => StorefrontLocationDto(
    businessId: 'business-1',
    id: id,
    name: this.name,
    address: address,
    latitude: latitude,
    longitude: longitude,
    phoneNumber: phoneNumber,
    businessDisplayName: name ?? businessDisplayName,
    rating: rating ?? this.rating,
    acceptsBookings: acceptsBookings ?? this.acceptsBookings,
    availability: availability ?? this.availability,
    canOrder: canOrder,
  );
}

void main() {
  testWidgets('shows every restaurant on the photo wall', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('Le Baobab'), findsOneWidget);
    expect(find.text('Café Bamako'), findsOneWidget);
    expect(find.text(_l10n(tester).exploreTitle), findsOneWidget);
  });

  testWidgets('has a search bar with a Search button and the filter chips under it', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    expect(find.text(l10n.searchAction), findsOneWidget);
    expect(find.text(l10n.filterOpenNow), findsOneWidget);
    expect(find.text(l10n.filterTopRated), findsOneWidget);
    expect(find.widgetWithText(AmansiFilterChip, l10n.filterTableBooking), findsOneWidget);
  });

  testWidgets('typing in the search narrows the list as you type', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'bao');
    await tester.pumpAndSettle();

    expect(find.text('Le Baobab'), findsOneWidget);
    expect(find.text('Chez Fatou'), findsNothing);
  });

  testWidgets('says nothing matches, and clearing brings everything back', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(l10n.noRestaurantsMatchMessage), findsOneWidget);

    await tester.tap(find.text(l10n.clearFiltersAction));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);
  });

  testWidgets('the chips filter the list and can be combined with the search', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.filterOpenNow));
    await tester.pumpAndSettle();
    expect(find.text('Le Baobab'), findsNothing);

    await tester.tap(find.text(l10n.filterTopRated));
    await tester.pumpAndSettle();
    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('Café Bamako'), findsNothing);
  });

  testWidgets('the banner invites to book a table and switches on the table booking filter', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    final l10n = _l10n(tester);
    expect(find.text(l10n.exploreBannerTitle), findsOneWidget);

    await tester.tap(find.text(l10n.exploreBannerAction));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text('Le Baobab'), findsNothing);
    expect(find.text('Café Bamako'), findsNothing);
  });

  testWidgets('a request from Home puts the cursor in the search bar', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(ExploreScreen)));

    container.read(exploreSearchRequestProvider.notifier).state++;
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus, isTrue);
  });

  testWidgets('shows a retry button when the restaurants fail to load', (tester) async {
    final repository = FakeStorefrontRepository()..listError = Exception('boom');
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorRetryView), findsOneWidget);

    repository
      ..listError = null
      ..locations = _three();
    await tester.tap(find.text(_l10n(tester).tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('says so when no restaurant is nearby', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()));
    await tester.pumpAndSettle();

    expect(find.text(_l10n(tester).noNearbyRestaurantsMessage), findsOneWidget);
    expect(find.byType(AmansiFilterChip), findsNothing);
    expect(find.text(_l10n(tester).exploreBannerTitle), findsNothing);
    expect(find.byType(ExploreBannerButton), findsNothing);
  });

  testWidgets('the chips are grey on the white search strip so they can be seen', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    final chip = tester.widget<AmansiFilterChip>(find.byType(AmansiFilterChip).first);
    expect(chip.backgroundColor, AmansiColors.surfaceMuted);
  });

  testWidgets('the banner button uses the second colour', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    final pill = tester.widget<Container>(
      find.descendant(of: find.byType(ExploreBannerButton), matching: find.byType(Container)),
    );
    expect((pill.decoration! as BoxDecoration).color, AmansiColors.accent);
  });

  testWidgets('uses Material controls on Android', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('uses Cupertino controls on iOS', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three(), platform: TargetPlatform.iOS));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(AmansiFilterChip), findsNWidgets(5));
  });

  testWidgets('ranks the best rated places once there are at least two', (tester) async {
    final places = [
      ..._three(),
      buildLocation(id: 'd').copyForTest(name: 'La Terrasse', rating: const RatingSummaryDto(average: 4.9, count: 12)),
    ];
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = places));
    await tester.pumpAndSettle();

    final ranking = find.byType(ExploreRanking);
    double left(String name) => tester.getTopLeft(find.descendant(of: ranking, matching: find.text(name))).dx;
    expect(left('La Terrasse'), lessThan(left('Chez Fatou')));
    expect(find.descendant(of: ranking, matching: find.text('Café Bamako')), findsNothing);
  });

  testWidgets('no ranking is shown for a single well rated place', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();

    expect(find.byType(ExploreRanking), findsNothing);
  });

  testWidgets('searching swaps the photo wall for a list of results', (tester) async {
    await tester.pumpWidget(_harness(FakeStorefrontRepository()..locations = _three()));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePhotoWall), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bao');
    await tester.pumpAndSettle();

    expect(find.byType(ExplorePhotoWall), findsNothing);
    expect(find.byType(AmansiRestaurantCard), findsOneWidget);
  });
}
