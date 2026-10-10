import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:user_app/features/promotions/data/active_promotion_dto.dart';
import 'package:user_app/features/promotions/data/coupon_offer_dto.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/features/promotions/presentation/widgets/promotion_banners.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_promotions_repository.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  List<ActivePromotionDto> promotions = const [],
  List<CouponOfferDto> coupons = const [],
  Locale locale = const Locale('fr'),
}) async {
  final repository = FakePromotionsRepository()
    ..offers = {'loc-1': LocationOffersDto(locationId: 'loc-1', promotions: promotions, coupons: coupons)};
  final container = ProviderContainer(overrides: [promotionsRepositoryProvider.overrideWithValue(repository)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: PromotionBanners(locationId: 'loc-1')),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Finder _text(String expected) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data?.replaceAll(RegExp(r'\s'), ' ') == expected);

void main() {
  testWidgets('says what each automatic offer takes off', (tester) async {
    await _pump(
      tester,
      promotions: [
        buildPromotion(id: 'a', value: 1500),
        buildPromotion(id: 'b', kind: 'FIXED', value: 1000, minimumOrder: 8000),
        buildPromotion(id: 'c', target: 'DELIVERY_FEE', value: 10000),
        buildPromotion(id: 'd', target: 'DELIVERY_FEE', kind: 'FIXED', value: 500, newCustomersOnly: true),
      ],
    );

    expect(find.text('15 % de réduction sur votre commande'), findsOneWidget);
    expect(_text('1 000 FCFA de réduction sur votre commande'), findsOneWidget);
    expect(_text('Dès 8 000 FCFA de repas'), findsOneWidget);
    expect(find.text('Livraison offerte'), findsOneWidget);
    expect(_text('500 FCFA de réduction sur la livraison'), findsOneWidget);
    expect(find.text('Pour les nouveaux clients'), findsOneWidget);
  });

  testWidgets('speaks English when the app does', (tester) async {
    await _pump(tester, promotions: [buildPromotion(value: 1250)], locale: const Locale('en'));

    expect(find.text('12.5% off your order'), findsOneWidget);
  });

  testWidgets('lists the codes of the restaurant and uses one for the next order', (tester) async {
    final container = await _pump(
      tester,
      coupons: [
        buildCouponOffer(code: 'AWA10', description: 'Merci !'),
        buildCouponOffer(code: 'FREESHIP', target: 'DELIVERY_FEE', value: 10000),
      ],
      locale: const Locale('en'),
    );

    expect(find.text('Promo codes'), findsOneWidget);
    expect(find.text('AWA10'), findsOneWidget);
    expect(find.text('10% off your order'), findsOneWidget);
    expect(find.text('Merci !'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byKey(const Key('coupon-AWA10')), matching: find.text('Use')));
    await tester.pump();

    expect(container.read(checkoutCouponProvider), 'AWA10');
    expect(find.text('Code AWA10 will be applied to your order.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('shows nothing when there is no offer', (tester) async {
    await _pump(tester);

    expect(find.byKey(const Key('promotion-p-1')), findsNothing);
    expect(find.text('Codes promo'), findsNothing);
  });
}
