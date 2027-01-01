import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/presentation/screens/order_preparing_screen.dart';
import 'package:user_app/features/payment/data/card_payment_outcome.dart';
import 'package:user_app/features/payment/data/payment_status.dart';
import 'package:user_app/features/payment/presentation/order_payment_screen.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/payment/presentation/screens/payment_screen.dart';
import 'package:user_app/features/payment/presentation/widgets/payment_success_sheet.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../addresses/support/fakes.dart';
import '../../checkout/support/fakes.dart';
import '../../home/support/fakes.dart';
import '../../restaurant/support/fakes.dart';

final _placedAt = DateTime.utc(2026, 9, 26, 12);

class _Harness {
  _Harness({required this.payments, required this.launcher});

  final FakePaymentRepository payments;
  final FakeCardPaymentLauncher launcher;
}

Future<_Harness> _pump(
  WidgetTester tester, {
  OrderDto? order,
  DateTime? now,
  TargetPlatform platform = TargetPlatform.android,
  FakePaymentRepository? payments,
  FakeCardPaymentLauncher? launcher,
}) async {
  final harness = _Harness(
    payments: payments ?? FakePaymentRepository(),
    launcher: launcher ?? FakeCardPaymentLauncher(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storefrontRepositoryProvider.overrideWithValue(FakeStorefrontRepository()..locations = [buildLocation()]),
        addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        paymentRepositoryProvider.overrideWithValue(harness.payments),
        cardPaymentLauncherProvider.overrideWithValue(harness.launcher),
        clockProvider.overrideWithValue(() => now ?? _placedAt.add(const Duration(seconds: 5))),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => orderPaymentScreen(order ?? buildOrder(placedAt: _placedAt))),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return harness;
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(PaymentScreen)));

void main() {
  testWidgets('shows the amount to pay and the time left to pay', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text('9,425 FCFA'), findsOneWidget);
    expect(find.text(l10n.paymentTimeLeft('14:55')), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('counts down every second', (tester) async {
    await _pump(tester, now: _placedAt.add(const Duration(minutes: 14, seconds: 58)));
    final l10n = _l10n(tester);

    expect(find.text(l10n.paymentTimeLeft('00:02')), findsOneWidget);
  });

  testWidgets('leaves to the first screen with a message when the time to pay is over', (tester) async {
    await _pump(tester, now: _placedAt.add(const Duration(minutes: 15, seconds: 1)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(find.text(AppLocalizations.of(tester.element(find.text('open'))).paymentExpired), findsOneWidget);
  });

  testWidgets('is titled Order, with the order details on the right', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.paymentTitle), findsOneWidget);
    expect(find.text(l10n.paymentOrderDetails), findsOneWidget);
  });

  testWidgets('lists the card, Orange Money and Moov Money in one card, the card being chosen', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.paymentMethodCard), findsOneWidget);
    expect(find.text(l10n.paymentMethodOrangeMoney), findsOneWidget);
    expect(find.text(l10n.paymentMethodMoovMoney), findsOneWidget);
    expect(find.byType(AmansiIcon), findsWidgets);
    final selected = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((node) => node.properties.selected == true);
    expect(selected.length, 1);
  });

  testWidgets('tapping Orange Money or Moov Money says it is coming soon and keeps the card chosen', (tester) async {
    final harness = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentMethodOrangeMoney));
    await tester.pumpAndSettle();
    expect(find.text(l10n.paymentMethodComingSoonMessage(l10n.paymentMethodOrangeMoney)), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentMethodMoovMoney));
    await tester.pumpAndSettle();
    expect(find.text(l10n.paymentMethodComingSoonMessage(l10n.paymentMethodMoovMoney)), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    expect(harness.payments.started, ['order-1']);
  });

  testWidgets('paying starts the payment, opens the card sheet with the keys and then shows the success', (
    tester,
  ) async {
    final harness = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(harness.payments.started, ['order-1']);
    expect(harness.launcher.calls.single.publishableKey, 'pk_test_123');
    expect(harness.launcher.calls.single.clientSecret, 'secret_123');
    expect(find.byType(PaymentSuccessSheet), findsOneWidget);
    expect(find.text('${l10n.paymentSuccessTitle} 9,425 FCFA'), findsOneWidget);
    expect(find.text(l10n.paymentMethodCard), findsWidgets);
    expect(find.text(l10n.paymentSuccessMessage), findsOneWidget);
  });

  testWidgets('waits for the bank confirmation before saying the payment succeeded', (tester) async {
    final payments = FakePaymentRepository()
      ..statuses = [PaymentStatus.pending, PaymentStatus.pending, PaymentStatus.captured];
    await _pump(tester, payments: payments);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pump();
    await tester.pump();
    expect(find.byType(PaymentSuccessSheet), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(payments.statusCalls, 3);
    expect(payments.confirmCalls, 3);
    expect(find.byType(PaymentSuccessSheet), findsOneWidget);
  });

  testWidgets('closing the success shows that the restaurant is preparing the meal', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentDoneAction));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentScreen), findsNothing);
    expect(find.byType(OrderPreparingScreen), findsOneWidget);
    expect(find.text(l10n.orderPreparingTitle), findsOneWidget);
  });

  testWidgets('the preparing screen goes back to the first screen when done', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentDoneAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentDoneAction));
    await tester.pumpAndSettle();

    expect(find.byType(OrderPreparingScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('the preparing screen opens the order details and suggests restaurants', (tester) async {
    await _pump(
      tester,
      order: buildOrder(placedAt: _placedAt, note: 'No spice'),
    );
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentDoneAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.orderPreparingMoreRestaurants), findsOneWidget);
    expect(find.text('Chez Fatou'), findsOneWidget);

    await tester.tap(find.text(l10n.orderViewDetailsAction));
    await tester.pumpAndSettle();
    expect(find.text('No spice'), findsOneWidget);
  });

  testWidgets('says so when the payment is not confirmed in time instead of claiming success', (tester) async {
    final payments = FakePaymentRepository()..statuses = [PaymentStatus.pending];
    await _pump(tester, payments: payments);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text(l10n.paymentPending), findsOneWidget);
    expect(find.byType(PaymentSuccessSheet), findsNothing);
  });

  testWidgets('a failed bank payment shows an error and lets the customer try again', (tester) async {
    final launcher = FakeCardPaymentLauncher()..outcome = CardPaymentOutcome.failed;
    final harness = await _pump(tester, launcher: launcher);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text(l10n.paymentFailed), findsOneWidget);
    expect(harness.payments.statusCalls, 0);

    launcher.outcome = CardPaymentOutcome.succeeded;
    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    expect(find.text(l10n.paymentFailed), findsNothing);
    expect(find.byType(PaymentSuccessSheet), findsOneWidget);
  });

  testWidgets('shows the reason Stripe gives when the card sheet cannot start', (tester) async {
    final launcher = FakeCardPaymentLauncher()
      ..outcome = CardPaymentOutcome.failed
      ..failureMessage = 'The Stripe sheet could not start';
    await _pump(tester, launcher: launcher);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text('The Stripe sheet could not start'), findsOneWidget);
    expect(find.text(l10n.paymentFailed), findsNothing);
  });

  testWidgets('closing the card sheet is not an error', (tester) async {
    final launcher = FakeCardPaymentLauncher()..outcome = CardPaymentOutcome.cancelled;
    await _pump(tester, launcher: launcher);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text(l10n.paymentFailed), findsNothing);
    expect(find.text(l10n.paymentConfirm), findsOneWidget);
  });

  testWidgets('says card payment is unavailable when the server gives no publishable key', (tester) async {
    final payments = FakePaymentRepository()..publishableKey = null;
    final harness = await _pump(tester, payments: payments);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text(l10n.paymentUnavailable), findsOneWidget);
    expect(harness.launcher.calls, isEmpty);
  });

  testWidgets('shows a server error when the payment cannot be started', (tester) async {
    final payments = FakePaymentRepository()..startError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, payments: payments);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(find.text(ApiErrorStrings.of(tester.element(find.byType(PaymentScreen))).network), findsOneWidget);
  });

  testWidgets('the order details open as a dialog with the address, the dishes, the amounts and the note', (
    tester,
  ) async {
    await _pump(
      tester,
      order: buildOrder(placedAt: _placedAt, note: 'No spice'),
    );
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentOrderDetails));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text(l10n.orderDetailsDeliveryAddress), findsOneWidget);
    expect(find.text('blue gate near Total station'), findsOneWidget);
    expect(find.textContaining('Awa'), findsOneWidget);
    expect(find.textContaining('70****01'), findsOneWidget);
    expect(find.text('Chez Fatou'), findsWidgets);
    expect(find.text(l10n.orderDetailsItems), findsOneWidget);
    expect(find.text('2 × Cheeseburger'), findsOneWidget);
    expect(find.text(l10n.orderDetailsQuantityPrice(2, '2,500 FCFA')), findsOneWidget);
    expect(find.text(l10n.orderDetailsTimeline), findsOneWidget);
    expect(find.text(l10n.checkoutDeliveryFeeLabel), findsOneWidget);
    expect(find.text(l10n.checkoutServiceFeeLabel), findsOneWidget);
    expect(find.text(l10n.orderDetailsNote), findsOneWidget);
    expect(find.text('No spice'), findsOneWidget);
    expect(find.textContaining('+223'), findsNothing);
  });

  testWidgets('the order details have no note section when there is no note', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentOrderDetails));
    await tester.pumpAndSettle();

    expect(find.text(l10n.orderDetailsNote), findsNothing);
  });

  testWidgets('the order details close with the cross', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentOrderDetails));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(AmansiIconButton)));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('uses Material controls on Android', (tester) async {
    await _pump(tester);

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
    final style = tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
    expect(style.shape?.resolve({}), isA<StadiumBorder>());
  });

  testWidgets('uses Cupertino controls on iOS', (tester) async {
    await _pump(tester, platform: TargetPlatform.iOS);

    expect(find.byType(CupertinoButton), findsWidgets);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.byType(AmansiButton), findsOneWidget);
    final confirm = find.ancestor(of: find.text(_l10n(tester).paymentConfirm), matching: find.byType(CupertinoButton));
    expect(tester.widget<CupertinoButton>(confirm).borderRadius, BorderRadius.circular(23));
  });
}
