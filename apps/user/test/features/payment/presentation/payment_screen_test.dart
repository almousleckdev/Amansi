import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/time/clock_provider.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/payment/data/card_payment_launcher.dart';
import 'package:user_app/features/payment/data/payment_dto.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/payment/presentation/screens/payment_screen.dart';
import 'package:user_app/features/payment/presentation/widgets/payment_success_sheet.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../checkout/support/fakes.dart';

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
  final harness = _Harness(payments: payments ?? FakePaymentRepository(), launcher: launcher ?? FakeCardPaymentLauncher());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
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
                MaterialPageRoute<void>(builder: (_) => PaymentScreen(order: order ?? buildOrder(placedAt: _placedAt))),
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

  testWidgets('offers the card now and shows Orange Money and Moov Money as coming soon', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.paymentMethodCard), findsOneWidget);
    expect(find.text(l10n.paymentMethodOrangeMoney), findsOneWidget);
    expect(find.text(l10n.paymentMethodMoovMoney), findsOneWidget);
    expect(find.text(l10n.paymentMethodComingSoon), findsNWidgets(2));
  });

  testWidgets('a method that is coming soon cannot be chosen to pay', (tester) async {
    final harness = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentMethodOrangeMoney));
    await tester.pump();

    expect(harness.payments.started, isEmpty);
  });

  testWidgets('paying starts the payment, opens the card sheet with the keys and then shows the success', (tester) async {
    final harness = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();

    expect(harness.payments.started, ['order-1']);
    expect(harness.launcher.calls.single.publishableKey, 'pk_test_123');
    expect(harness.launcher.calls.single.clientSecret, 'secret_123');
    expect(find.byType(PaymentSuccessSheet), findsOneWidget);
    expect(find.text(l10n.paymentSuccessTitle), findsOneWidget);
  });

  testWidgets('waits for the bank confirmation before saying the payment succeeded', (tester) async {
    final payments = FakePaymentRepository()..statuses = [PaymentStatus.pending, PaymentStatus.pending, PaymentStatus.captured];
    await _pump(tester, payments: payments);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pump();
    await tester.pump();
    expect(find.byType(PaymentSuccessSheet), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(payments.statusCalls, 3);
    expect(find.byType(PaymentSuccessSheet), findsOneWidget);
  });

  testWidgets('closing the success returns to the first screen', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentConfirm));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.paymentSuccessAction));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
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

    expect(find.text(l10n.networkError), findsOneWidget);
  });

  testWidgets('the order details open with the dishes, the fees and the delivery address', (tester) async {
    await _pump(tester, order: buildOrder(placedAt: _placedAt, note: 'No spice'));
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.paymentOrderDetails));
    await tester.pumpAndSettle();

    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('x2'), findsOneWidget);
    expect(find.text(l10n.checkoutDeliveryFeeLabel), findsOneWidget);
    expect(find.text(l10n.checkoutServiceFeeLabel), findsOneWidget);
    expect(find.text('blue gate near Total station'), findsOneWidget);
    expect(find.text('No spice'), findsOneWidget);
  });

  testWidgets('uses Material controls on Android', (tester) async {
    await _pump(tester);

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('uses Cupertino controls on iOS', (tester) async {
    await _pump(tester, platform: TargetPlatform.iOS);

    expect(find.byType(CupertinoButton), findsWidgets);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.byType(AmansiButton), findsOneWidget);
  });
}
