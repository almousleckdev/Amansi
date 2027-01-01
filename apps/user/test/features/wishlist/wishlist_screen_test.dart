import 'package:user_app/features/remembered/presentation/remembered_restaurant_tile.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:user_app/features/wishlist/presentation/widgets/wishlist_tile.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../support/chat_test_overrides.dart';
import '../addresses/support/fakes.dart';
import '../home/support/fakes.dart' as home;
import 'support/fake_wishlist_repository.dart';

void main() {
  late FakeWishlistRepository repository;

  setUp(() => repository = FakeWishlistRepository());

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...chatTestOverrides(),
          wishlistRepositoryProvider.overrideWithValue(repository),
          addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          locationServiceProvider.overrideWithValue(home.FakeLocationService()),
          storefrontRepositoryProvider.overrideWithValue(home.FakeStorefrontRepository()),
        ],
        child: MaterialApp(
          theme: ThemeData(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WishlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(WishlistScreen)));
  }

  testWidgets('shows the saved restaurants with what the customer needs to choose', (tester) async {
    repository.entries = [
      wishlistEntry(),
      wishlistEntry(businessId: 'b-2', name: 'Le Jardin', availability: 'CLOSED', rating: null, distance: null),
    ];

    await pump(tester);

    expect(find.byType(WishlistTile), findsNWidgets(2));
    expect(find.text('Chez Awa'), findsOneWidget);
    expect(find.text('ACI 2000, Bamako'), findsNWidgets(2));
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('★ 4.5 (12)'), findsOneWidget);
    expect(find.text('1.2 km'), findsOneWidget);
  });

  testWidgets('shows a loading placeholder first', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wishlistRepositoryProvider.overrideWithValue(repository),
          addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          locationServiceProvider.overrideWithValue(home.FakeLocationService()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WishlistScreen(),
        ),
      ),
    );

    expect(find.byType(WishlistTile), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('invites the customer to save a restaurant when the list is empty', (tester) async {
    final l10n = await pump(tester);

    expect(find.text(l10n.wishlistEmpty), findsOneWidget);
    expect(find.text(l10n.wishlistEmptyMessage), findsOneWidget);
  });

  testWidgets('offers a retry when the list cannot be loaded', (tester) async {
    repository.loadFailure = const ApiException(kind: ApiErrorKind.network);
    await pump(tester);
    expect(find.byType(WishlistTile), findsNothing);

    repository.loadFailure = null;
    repository.entries = [wishlistEntry()];
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.byType(WishlistTile), findsOneWidget);
  });

  testWidgets('removing a restaurant takes it out and confirms', (tester) async {
    repository.entries = [wishlistEntry(), wishlistEntry(businessId: 'b-2', name: 'Le Jardin')];
    final l10n = await pump(tester);

    await tester.tap(find.byKey(RememberedRestaurantTile.removeKey).first);
    await tester.pumpAndSettle();

    expect(find.text('Chez Awa'), findsNothing);
    expect(find.text('Le Jardin'), findsOneWidget);
    expect(find.text(l10n.wishlistRemoved), findsOneWidget);
    expect(repository.calls, contains('remove:business-1'));
  });

  testWidgets('says so when a restaurant could not be removed and keeps it', (tester) async {
    repository.entries = [wishlistEntry()];
    repository.removeFailure = const ApiException(kind: ApiErrorKind.network);
    await pump(tester);

    await tester.tap(find.byKey(RememberedRestaurantTile.removeKey));
    await tester.pumpAndSettle();

    expect(find.text('Chez Awa'), findsOneWidget);
    expect(find.text(ApiErrorStrings.of(tester.element(find.byType(WishlistScreen))).network), findsOneWidget);
  });

  testWidgets('opening a saved restaurant goes to its page', (tester) async {
    repository.entries = [wishlistEntry()];
    await pump(tester);

    await tester.tap(find.text('Chez Awa'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RestaurantScreen), findsOneWidget);
  });

  testWidgets('a restaurant that is no longer available cannot be opened and says why', (tester) async {
    repository.entries = [wishlistEntry(available: false)];
    final l10n = await pump(tester);
    expect(find.text(l10n.wishlistUnavailable), findsOneWidget);

    await tester.tap(find.text('Chez Awa'));
    await tester.pump();

    expect(find.byType(RestaurantScreen), findsNothing);
    expect(find.text(l10n.wishlistUnavailable), findsNWidgets(2));
  });

  testWidgets('uses a heart that matches the platform', (tester) async {
    repository.entries = [wishlistEntry()];
    await pump(tester, platform: TargetPlatform.iOS);

    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('speaks French', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    expect(find.text('Liste de souhaits'), findsOneWidget);
    expect(find.text('Aucun restaurant enregistré'), findsOneWidget);
  });
}
