import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/checkout/data/checkout_quote_dto.dart';
import 'package:user_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:user_app/features/checkout/presentation/widgets/checkout_gift_notice.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

Future<void> _pump(WidgetTester tester, Map<String, dynamic>? gift) async {
  Map<String, dynamic> money(int amount) => {'amountMinorUnits': amount, 'currency': 'XOF'};
  final quote = CheckoutQuoteDto.fromJson({
    'subtotal': money(5000),
    'deliveryFee': money(500),
    'commission': money(250),
    'total': money(5750),
    'distanceMeters': 900,
    'canOrder': true,
    'gift': gift,
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [checkoutQuoteProvider.overrideWith((ref) async => quote)],
      child: const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: CheckoutGiftNotice()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Map<String, dynamic> _gift(String state, [int missing = 0]) => {
  'productId': 'p-1',
  'dishName': 'Riz au gras',
  'state': state,
  'missingFood': {'amountMinorUnits': missing, 'currency': 'XOF'},
};

void main() {
  testWidgets('says that the dish is offered in this order', (tester) async {
    await _pump(tester, _gift('USED'));
    expect(find.text('Votre Riz au gras est offert'), findsOneWidget);
  });

  testWidgets('says what is missing before the gift can be used', (tester) async {
    await _pump(tester, _gift('NOT_ENOUGH_FOOD', 1200));
    expect(find.textContaining(RegExp(r'1\s200')), findsOneWidget);
  });

  testWidgets('reminds of the gift when its dish is not in the basket', (tester) async {
    await _pump(tester, _gift('DISH_NOT_ORDERED'));
    expect(find.text('Ajoutez ce plat au panier pour en profiter.'), findsOneWidget);
  });

  testWidgets('stays silent without a gift or with a state this version does not know', (tester) async {
    await _pump(tester, null);
    expect(find.byType(AmansiOfferStrip), findsNothing);
    await _pump(tester, _gift('SOMETHING_NEW'));
    expect(find.byType(AmansiOfferStrip), findsNothing);
  });
}
