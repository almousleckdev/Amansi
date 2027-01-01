import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/home/presentation/providers/nearby_storefront_list_provider.dart';
import 'package:user_app/features/promotions/data/coupon_gift_reason.dart';
import 'package:user_app/features/promotions/presentation/widgets/gift_of_the_day.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../restaurant/support/fakes.dart';
import 'support/fake_promotions_repository.dart';
import 'support/fixed_nearby_storefronts.dart';

const _title = 'Bonne année, un cadeau pour vous';

class _Phone {
  _Phone(this.tester, this.repository);

  final WidgetTester tester;
  final FakePromotionsRepository repository;
  final navigator = GlobalKey<NavigatorState>();
  var now = DateTime.utc(2027, 1, 1, 12);
  late final ProviderContainer container;

  Future<void> open({
    bool signedIn = true,
    bool restaurantNearby = true,
    TargetPlatform platform = TargetPlatform.android,
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container = ProviderContainer(
      overrides: [
        isSignedInProvider.overrideWithValue(signedIn),
        promotionsRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => now),
        nearbyStorefrontListProvider.overrideWith(
          () => FixedNearbyStorefronts(restaurantNearby ? [buildLocation()] : const []),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigator,
          theme: ThemeData(platform: platform),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GiftOfTheDay(child: Scaffold(body: Text('accueil'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> comeBack() async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }
}

FakePromotionsRepository _withGift() =>
    FakePromotionsRepository()
      ..gift = buildCustomerCoupon(giftReason: CouponGiftReason.campaign, campaignTitle: 'Bonne année');

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('the coupon received today is shown once on ${platform.name}', (tester) async {
      final phone = _Phone(tester, _withGift());
      await phone.open(platform: platform);

      expect(find.text(_title), findsOneWidget);
      expect(find.text('Encore 6 jours'), findsOneWidget);
      await tester.tap(find.text('Choisir un repas'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);

      await phone.comeBack();
      expect(phone.repository.giftRequests, 1);

      phone.now = DateTime.utc(2027, 1, 2, 8);
      await phone.comeBack();
      expect(phone.repository.giftRequests, 2);
      expect(find.text(_title), findsOneWidget);
    });
  }

  testWidgets('the close button puts it away', (tester) async {
    await _Phone(tester, _withGift()).open();

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();

    expect(find.text(_title), findsNothing);
  });

  testWidgets('nothing is shown when the server gave nothing', (tester) async {
    final phone = _Phone(tester, FakePromotionsRepository());
    await phone.open();

    expect(phone.repository.giftRequests, 1);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Choisir un repas'), findsNothing);
  });

  testWidgets('nothing is asked for a guest', (tester) async {
    final guest = _Phone(tester, _withGift());
    await guest.open(signedIn: false);
    expect(guest.repository.giftRequests, 0);
  });

  testWidgets('no coupon is spent on a customer no restaurant can serve', (tester) async {
    final far = _Phone(tester, _withGift());
    await far.open(restaurantNearby: false);
    expect(far.repository.giftRequests, 0);
  });

  testWidgets('it never opens over another screen, such as the checkout', (tester) async {
    final phone = _Phone(tester, _withGift()..couponError = const ApiException(kind: ApiErrorKind.network));
    await phone.open();
    expect(phone.repository.giftRequests, 1);

    phone.repository.couponError = null;
    unawaited(
      phone.navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('panier')))),
    );
    await tester.pumpAndSettle();
    await phone.comeBack();
    expect(phone.repository.giftRequests, 1);

    phone.navigator.currentState!.pop();
    await tester.pumpAndSettle();
    phone.container.read(shellTabProvider.notifier).state = ShellTab.orders;
    await tester.pumpAndSettle();
    await phone.comeBack();
    expect(phone.repository.giftRequests, 1);

    phone.container.read(shellTabProvider.notifier).state = ShellTab.home;
    await tester.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
  });

  for (final textScale in [1.8, 2.4]) {
    testWidgets('it fits a small phone with letters $textScale times larger', (tester) async {
      await _Phone(tester, _withGift()).open(textScale: textScale, size: const Size(320, 568));

      expect(find.text(_title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
