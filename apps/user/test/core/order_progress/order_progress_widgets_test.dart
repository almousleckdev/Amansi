import 'package:amansi_order_progress/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/order_progress/order_progress_api_provider.dart';
import 'package:user_app/core/order_progress/order_progress_display_provider.dart';
import 'package:user_app/core/order_progress/order_progress_scope.dart';
import 'package:user_app/core/order_progress/order_progress_watcher.dart';
import 'package:user_app/core/push/may_receive_pushes_provider.dart';
import 'package:user_app/features/orders/presentation/providers/active_order_id_provider.dart';
import 'package:user_app/features/orders/presentation/providers/order_tracking_provider.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../support/fake_order_progress_api.dart';

void main() {
  late FakeOrderProgressApi api;
  late FakeOrderProgressDisplay display;
  late StateProvider<String?> active;
  late StateProvider<bool> allowed;

  setUp(() {
    api = FakeOrderProgressApi();
    display = FakeOrderProgressDisplay();
    active = StateProvider((ref) => 'order-1');
    allowed = StateProvider((ref) => true);
  });

  Future<ProviderContainer> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderProgressApiProvider.overrideWithValue(api),
          orderProgressDisplayProvider.overrideWithValue(display),
          mayReceivePushesProvider.overrideWith((ref) async => ref.watch(allowed)),
          activeOrderIdProvider.overrideWith((ref) async => ref.watch(active)),
          orderTrackingProvider.overrideWith((ref, orderId) => throw StateError(orderId)),
        ],
        child: const OrderProgressScope(
          child: MaterialApp(
            locale: Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OrderProgressWatcher(child: SizedBox()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(OrderProgressWatcher)));
  }

  testWidgets('the running order is shown in the language of the app', (tester) async {
    await pump(tester);

    expect(display.starts, 1);
    expect(display.shown.single.orderId, 'order-1');
    expect(display.shown.single.headline, 'fr');
  });

  testWidgets('an order that ended is read once more so that its card closes', (tester) async {
    final container = await pump(tester);

    api.stage = 'CLOSED';
    container.read(active.notifier).state = null;
    await tester.pump();
    await tester.pump();

    expect(display.shown.last.stage, 'CLOSED');
    expect(api.asked, ['order-1', 'order-1']);
  });

  testWidgets('an order the server has no card for shows nothing', (tester) async {
    api.failure = ApiErrorKind.accountNotFound;
    await pump(tester);

    expect(display.shown, isEmpty);
  });

  testWidgets('signing out clears the lock screen', (tester) async {
    final container = await pump(tester);

    container.read(allowed.notifier).state = false;
    await tester.pump();
    await tester.pump();

    expect(display.clears, 1);
  });

  testWidgets('a tap opens the order once, also when it came before the screen', (tester) async {
    display.tappedOrder.value = 'order-7';
    await pump(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(tester.widget<OrderTrackingScreen>(find.byType(OrderTrackingScreen)).orderId, 'order-7');
    expect(display.tappedOrder.value, isNull);
  });
}
