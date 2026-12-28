import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/wishlist/presentation/providers/wishlist_list_controller.dart';
import 'package:user_app/features/wishlist/presentation/providers/wishlist_status_controller.dart';

import '../home/support/fakes.dart' as home;
import '../addresses/support/fakes.dart';
import 'support/fake_wishlist_repository.dart';

void main() {
  late FakeWishlistRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeWishlistRepository();
    container = ProviderContainer(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        wishlistRepositoryProvider.overrideWithValue(repository),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
        locationServiceProvider.overrideWithValue(home.FakeLocationService()),
        addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      ],
    );
    addTearDown(container.dispose);
  });

  const conflict = ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'WISHLIST_FULL');

  group('status of one restaurant', () {
    Future<void> watch(String businessId) async {
      container.listen(wishlistStatusProvider(businessId), (_, _) {});
      await container.read(wishlistStatusProvider(businessId).future);
    }

    test('starts from what the server says', () async {
      repository.saved.add('b-1');

      await watch('b-1');

      expect(container.read(wishlistStatusProvider('b-1')).requireValue, isTrue);
      expect(container.read(wishlistStatusProvider('b-2').future), completion(isFalse));
    });

    test('toggling saves the restaurant and reports it is now saved', () async {
      await watch('b-1');

      final saved = await container.read(wishlistStatusProvider('b-1').notifier).toggle();

      expect(saved, isTrue);
      expect(repository.saved, {'b-1'});
      expect(container.read(wishlistStatusProvider('b-1')).requireValue, isTrue);
    });

    test('toggling again removes it', () async {
      repository.saved.add('b-1');
      await watch('b-1');

      final saved = await container.read(wishlistStatusProvider('b-1').notifier).toggle();

      expect(saved, isFalse);
      expect(repository.saved, isEmpty);
      expect(container.read(wishlistStatusProvider('b-1')).requireValue, isFalse);
    });

    test('shows the new state at once and goes back when the server refuses', () async {
      repository.addFailure = conflict;
      await watch('b-1');
      final states = <bool?>[];
      container.listen(wishlistStatusProvider('b-1'), (_, next) => states.add(next.valueOrNull));

      await expectLater(container.read(wishlistStatusProvider('b-1').notifier).toggle(), throwsA(conflict));

      expect(states, [true, false]);
      expect(repository.saved, isEmpty);
    });

    test('a change refreshes the saved list', () async {
      repository.entries = [wishlistEntry()];
      container.listen(wishlistListProvider, (_, _) {});
      await container.read(wishlistListProvider.future);
      await watch('b-2');
      final callsBefore = repository.calls.where((call) => call.startsWith('page')).length;

      await container.read(wishlistStatusProvider('b-2').notifier).toggle();
      await container.read(wishlistListProvider.future);

      expect(repository.calls.where((call) => call.startsWith('page')).length, greaterThan(callsBefore));
    });
  });

  group('saved list', () {
    Future<void> load() async {
      container.listen(wishlistListProvider, (_, _) {});
      await container.read(wishlistListProvider.future);
    }

    List<String> names() => container.read(wishlistListProvider).requireValue.items.map((e) => e.displayName).toList();

    test('loads the first page', () async {
      repository.entries = [wishlistEntry(), wishlistEntry(businessId: 'b-2', name: 'Le Jardin')];

      await load();

      expect(names(), ['Chez Awa', 'Le Jardin']);
      expect(container.read(wishlistListProvider).requireValue.hasMore, isFalse);
    });

    test('loads the next page when asked and stops at the end', () async {
      repository.pageSizeUsed = 1;
      repository.entries = [wishlistEntry(), wishlistEntry(businessId: 'b-2', name: 'Le Jardin')];
      await load();
      expect(names(), ['Chez Awa']);
      expect(container.read(wishlistListProvider).requireValue.hasMore, isTrue);

      await container.read(wishlistListProvider.notifier).loadMore();
      expect(names(), ['Chez Awa', 'Le Jardin']);
      expect(container.read(wishlistListProvider).requireValue.hasMore, isFalse);

      await container.read(wishlistListProvider.notifier).loadMore();
      expect(repository.calls.where((call) => call.startsWith('page')), ['page:0', 'page:1']);
    });

    test('does not ask twice for the same page while it is loading', () async {
      repository.pageSizeUsed = 1;
      repository.entries = [wishlistEntry(), wishlistEntry(businessId: 'b-2')];
      await load();

      final notifier = container.read(wishlistListProvider.notifier);
      await Future.wait([notifier.loadMore(), notifier.loadMore()]);

      expect(repository.calls.where((call) => call == 'page:1'), hasLength(1));
    });

    test('removing takes the restaurant out at once and tells the server', () async {
      repository.entries = [wishlistEntry(), wishlistEntry(businessId: 'b-2', name: 'Le Jardin')];
      await load();

      await container.read(wishlistListProvider.notifier).remove('business-1');

      expect(names(), ['Le Jardin']);
      expect(repository.calls, contains('remove:business-1'));
    });

    test('a failed removal brings the restaurant back', () async {
      repository.entries = [wishlistEntry()];
      repository.removeFailure = const ApiException(kind: ApiErrorKind.network);
      await load();

      await expectLater(
        container.read(wishlistListProvider.notifier).remove('business-1'),
        throwsA(isA<ApiException>()),
      );

      expect(names(), ['Chez Awa']);
    });

    test('a failure to load is reported', () async {
      repository.loadFailure = const ApiException(kind: ApiErrorKind.network);

      await expectLater(container.read(wishlistListProvider.future), throwsA(isA<ApiException>()));
    });
  });
}
