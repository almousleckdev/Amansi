import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/loyalty/data/loyalty_card_dto.dart';
import 'package:user_app/features/loyalty/data/loyalty_gift_dto.dart';
import 'package:user_app/features/loyalty/presentation/screens/my_loyalty_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_loyalty_repository.dart';

const _card = LoyaltyCardDto(
  id: 'c-1',
  locationId: 'l-1',
  businessName: 'Chez Fatou',
  visits: 7,
  visitsNeeded: 10,
  dishName: 'Riz au gras',
  minimum: MoneyDto(amountMinorUnits: 3000, currency: 'XOF'),
);

final _gift = LoyaltyGiftDto(
  id: 'g-1',
  locationId: 'l-2',
  businessName: 'Le Djoliba',
  dishName: 'Poulet braisé',
  expiresAt: DateTime.utc(2027, 3, 3, 12),
);

Future<void> _pump(
  WidgetTester tester,
  FakeLoyaltyRepository repository, {
  TargetPlatform platform = TargetPlatform.android,
  double textScale = 1,
  Size size = const Size(390, 1200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [loyaltyRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MyLoyaltyScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('shows the visits left and the gift that is ready on ${platform.name}', (tester) async {
      await _pump(
        tester,
        FakeLoyaltyRepository(cards: const [_card], gifts: [_gift]),
        platform: platform,
      );

      expect(find.text('7 sur 10'), findsOneWidget);
      expect(find.text('Encore 3 visites avant votre plat offert : Riz au gras'), findsOneWidget);
      expect(find.textContaining('Une visite par jour, à partir de'), findsOneWidget);
      expect(find.text('plat offert'), findsOneWidget);
      expect(find.text('Poulet braisé'), findsOneWidget);
      expect(find.text("Jusqu'au 3 mars"), findsOneWidget);
      expect(find.text('Prêt'), findsOneWidget);
    });
  }

  testWidgets('explains how cards start when there is none', (tester) async {
    await _pump(tester, FakeLoyaltyRepository());
    expect(find.text('Aucune carte pour le moment'), findsOneWidget);
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    await _pump(
      tester,
      FakeLoyaltyRepository(cards: const [_card], gifts: [_gift]),
      textScale: 2,
      size: const Size(320, 568),
    );
    expect(tester.takeException(), isNull);
  });
}
