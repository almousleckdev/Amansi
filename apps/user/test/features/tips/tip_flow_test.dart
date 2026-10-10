import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/payment/data/card_payment_outcome.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/tips/data/tip_status.dart';
import 'package:user_app/features/tips/presentation/screens/tip_history_screen.dart';
import 'package:user_app/features/tips/presentation/widgets/tip_action_tile.dart';
import 'package:user_app/features/tips/presentation/widgets/tip_amount_sheet.dart';
import 'package:user_app/features/tips/presentation/widgets/tip_history_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../checkout/support/fakes.dart';
import 'support/fake_tip_repository.dart';

void main() {
  late FakeTipRepository repository;
  late FakeCardPaymentLauncher launcher;

  setUp(() {
    repository = FakeTipRepository();
    launcher = FakeCardPaymentLauncher();
  });

  Future<AppLocalizations> pump(WidgetTester tester, Widget home, {Locale locale = const Locale('en')}) async {
    await initializeDateFormatting();
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tipRepositoryProvider.overrideWithValue(repository),
          cardPaymentLauncherProvider.overrideWithValue(launcher),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: home),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  group('tip button', () {
    testWidgets('is offered while the order can still be tipped', (tester) async {
      final l10n = await pump(tester, const TipActionTile(orderId: 'order-1'));

      expect(find.text(l10n.tipRiderAction), findsOneWidget);
    });

    testWidgets('is hidden when the window is closed', (tester) async {
      repository.status = tipStatus(canTip: false, reason: 'TIP_WINDOW_CLOSED');

      final l10n = await pump(tester, const TipActionTile(orderId: 'order-1'));

      expect(find.text(l10n.tipRiderAction), findsNothing);
    });

    testWidgets('shows what was tipped once the tip is paid', (tester) async {
      repository.status = tipStatus(canTip: false, reason: 'TIP_ALREADY_GIVEN', given: tip(amount: 1000));

      await pump(tester, const TipActionTile(orderId: 'order-1'));

      expect(find.textContaining('You tipped'), findsOneWidget);
      expect(find.byKey(TipActionTile.buttonKey), findsNothing);
    });

    testWidgets('picking an amount starts the tip, pays with the card sheet and confirms it', (tester) async {
      final l10n = await pump(tester, const TipActionTile(orderId: 'order-1'));

      await tester.tap(find.byKey(TipActionTile.buttonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('1,000'));
      await tester.pump();
      await tester.tap(find.byKey(TipAmountSheet.confirmKey));
      await tester.pumpAndSettle();

      expect(repository.calls, containsAllInOrder(['start:order-1:1000', 'confirm:order-1']));
      expect(launcher.calls.single.clientSecret, 'secret_tip');
      expect(find.text(l10n.tipThanks), findsOneWidget);
    });

    testWidgets('cancelling the card sheet confirms nothing', (tester) async {
      launcher.outcome = CardPaymentOutcome.cancelled;
      await pump(tester, const TipActionTile(orderId: 'order-1'));

      await tester.tap(find.byKey(TipActionTile.buttonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('500'));
      await tester.pump();
      await tester.tap(find.byKey(TipAmountSheet.confirmKey));
      await tester.pumpAndSettle();

      expect(repository.calls.where((call) => call.startsWith('confirm')), isEmpty);
    });

    testWidgets('a refused tip explains why', (tester) async {
      repository.startFailure = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'TIP_WINDOW_CLOSED');
      final l10n = await pump(tester, const TipActionTile(orderId: 'order-1'));

      await tester.tap(find.byKey(TipActionTile.buttonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('500'));
      await tester.pump();
      await tester.tap(find.byKey(TipAmountSheet.confirmKey));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorTipWindowClosed), findsOneWidget);
    });

    testWidgets('a payment that fails at the provider is reported', (tester) async {
      repository.confirmations = [TipStatus.failed];
      final l10n = await pump(tester, const TipActionTile(orderId: 'order-1'));

      await tester.tap(find.byKey(TipActionTile.buttonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('500'));
      await tester.pump();
      await tester.tap(find.byKey(TipAmountSheet.confirmKey));
      await tester.pumpAndSettle();

      expect(find.text(l10n.paymentFailed), findsOneWidget);
    });
  });

  group('amount sheet', () {
    Future<void> openSheet(WidgetTester tester) async {
      await pump(tester, const TipAmountSheet(minMinorUnits: 500, maxMinorUnits: 50000, currency: 'XOF'));
    }

    testWidgets('cannot be confirmed before an amount is chosen', (tester) async {
      await openSheet(tester);

      final button = tester.widget<ElevatedButton>(
        find.descendant(of: find.byKey(TipAmountSheet.confirmKey), matching: find.byType(ElevatedButton)),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a custom amount outside the limits is refused with the allowed range', (tester) async {
      await openSheet(tester);

      await tester.enterText(find.byKey(TipAmountSheet.customFieldKey), '100');
      await tester.pump();

      expect(find.textContaining('between'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.descendant(of: find.byKey(TipAmountSheet.confirmKey), matching: find.byType(ElevatedButton)),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a custom amount inside the limits can be confirmed', (tester) async {
      await openSheet(tester);

      await tester.enterText(find.byKey(TipAmountSheet.customFieldKey), '1500');
      await tester.pump();

      final button = tester.widget<ElevatedButton>(
        find.descendant(of: find.byKey(TipAmountSheet.confirmKey), matching: find.byType(ElevatedButton)),
      );
      expect(button.onPressed, isNotNull);
    });
  });

  group('tip history', () {
    testWidgets('lists the tips given', (tester) async {
      repository.givenTips = [
        tip(),
        tip(id: 'tip-2', orderReference: 'AMS-9', businessName: 'Le Jardin', amount: 2000),
      ];

      await pump(tester, const TipHistoryScreen());

      expect(find.byType(TipHistoryTile), findsNWidgets(2));
      expect(find.text('Chez Awa'), findsOneWidget);
      expect(find.textContaining('AMS-9'), findsOneWidget);
    });

    testWidgets('explains when no tip was given yet', (tester) async {
      final l10n = await pump(tester, const TipHistoryScreen());

      expect(find.text(l10n.tipHistoryEmpty), findsOneWidget);
    });
  });
}
