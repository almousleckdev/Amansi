import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/home/presentation/widgets/offer_card.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import '../../support/dispatch_json.dart';

void main() {
  final testNow = DateTime.utc(2026, 9, 26, 12);

  Widget harness(OfferDto offer, DateTime Function() clock) {
    return ProviderScope(
      overrides: [clockProvider.overrideWithValue(clock)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OfferCard(offer: offer, busy: false, onAccept: () {}, onDecline: () {}, onOpen: () {}),
        ),
      ),
    );
  }

  testWidgets('shows a ticking countdown to the offer expiry', (tester) async {
    final offer = OfferDto.fromJson(offerJson());
    var now = testNow;

    await tester.pumpWidget(harness(offer, () => now));
    await tester.pump();

    expect(find.text('00:48'), findsOneWidget);

    now = testNow.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('00:43'), findsOneWidget);
  });

  testWidgets('stops at zero once the offer has expired', (tester) async {
    final offer = OfferDto.fromJson(offerJson(expiresAt: '2026-09-26T11:59:58Z'));

    await tester.pumpWidget(harness(offer, () => testNow));
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('00:00'), findsOneWidget);
  });
}
