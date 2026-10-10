import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows the coming-soon title and message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OrdersScreen(),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(OrdersScreen)));
    expect(find.text(l10n.ordersComingSoonTitle), findsOneWidget);
    expect(find.text(l10n.ordersComingSoonMessage), findsOneWidget);
  });
}
