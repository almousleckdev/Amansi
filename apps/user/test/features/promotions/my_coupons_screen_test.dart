import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:user_app/features/promotions/data/coupon_gift_reason.dart';
import 'package:user_app/features/promotions/data/personal_coupon_state.dart';
import 'package:user_app/features/promotions/presentation/screens/my_coupons_screen.dart';
import 'package:user_app/features/promotions/presentation/widgets/customer_coupon_card.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_promotions_repository.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakePromotionsRepository repository, {
  TargetPlatform platform = TargetPlatform.android,
  double textScale = 1,
  Size size = const Size(390, 1400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final container = ProviderContainer(
    overrides: [
      promotionsRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => DateTime.utc(2027, 1, 1, 12)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MyCouponsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('shows each coupon with its amount, its conditions and its end on ${platform.name}', (tester) async {
      final repository = FakePromotionsRepository()
        ..held = [
          buildCustomerCoupon(
            code: 'TODAY',
            giftReason: CouponGiftReason.campaign,
            campaignTitle: 'Bonne année 2027',
            validUntil: DateTime.utc(2027, 1, 1, 23, 59),
          ),
          buildCustomerCoupon(code: 'BACK', giftReason: CouponGiftReason.comeBack),
          buildCustomerCoupon(code: 'USED', value: 750, state: PersonalCouponState.used),
        ];
      await _pump(tester, repository, platform: platform);

      expect(find.byType(CustomerCouponCard), findsNWidgets(2));
      expect(find.text('Bonne année 2027'), findsOneWidget);
      expect(find.text("Expire aujourd'hui à 23:59"), findsOneWidget);
      expect(find.text('Expire bientôt'), findsOneWidget);
      expect(find.text('Encore 6 jours'), findsOneWidget);
      expect(find.textContaining('tous les restaurants'), findsNWidgets(2));

      await tester.tap(find.text('Utilisés'));
      await tester.pumpAndSettle();
      expect(find.text('750'), findsOneWidget);
      expect(find.text('Utilisé'), findsOneWidget);
    });
  }

  testWidgets('a typed code is kept for the next order', (tester) async {
    final container = await _pump(tester, FakePromotionsRepository());
    final choice = container.listen(couponChoiceProvider, (_, _) {});

    expect(find.text('Aucun coupon ici'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'awa10');
    await tester.pump();
    await tester.tap(find.widgetWithText(AmansiButton, 'Appliquer'));
    await tester.pump();

    expect(choice.read(), 'AWA10');
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    final repository = FakePromotionsRepository()
      ..held = [buildCustomerCoupon(value: 10000, minimumOrder: 25000, validUntil: DateTime.utc(2027, 1, 2))];
    await _pump(tester, repository, textScale: 1.8, size: const Size(320, 1600));

    expect(tester.takeException(), isNull);
  });
}
