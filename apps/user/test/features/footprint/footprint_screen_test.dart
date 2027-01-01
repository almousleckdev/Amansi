import 'package:user_app/features/remembered/presentation/remembered_restaurant_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/footprint/presentation/screens/footprint_screen.dart';
import 'package:user_app/features/footprint/presentation/widgets/footprint_tile.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../home/support/fakes.dart' as home;
import '../../support/chat_test_overrides.dart';
import '../addresses/support/fakes.dart';
import 'support/fake_footprint_repository.dart';

void main() {
  late FakeFootprintRepository repository;

  setUp(() => repository = FakeFootprintRepository());

  Future<AppLocalizations> pump(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    await initializeDateFormatting();
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...chatTestOverrides(),
          footprintRepositoryProvider.overrideWithValue(repository),
          addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
          selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
          locationServiceProvider.overrideWithValue(home.FakeLocationService()),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FootprintScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(FootprintScreen)));
  }

  testWidgets('lists the viewed restaurants', (tester) async {
    repository.entries = [footprintEntry(), footprintEntry(businessId: 'b-2', name: 'Le Jardin')];

    await pump(tester);

    expect(find.byType(FootprintTile), findsNWidgets(2));
    expect(find.text('Chez Awa'), findsOneWidget);
    expect(find.text('Le Jardin'), findsOneWidget);
  });

  testWidgets('an empty footprint explains how it fills up', (tester) async {
    final l10n = await pump(tester);

    expect(find.text(l10n.footprintEmpty), findsOneWidget);
    expect(find.byKey(FootprintScreen.clearKey), findsNothing);
  });

  testWidgets('removing a restaurant calls the server and drops the row', (tester) async {
    repository.entries = [footprintEntry(), footprintEntry(businessId: 'b-2', name: 'Le Jardin')];
    await pump(tester);

    await tester.tap(find.byKey(RememberedRestaurantTile.removeKey).first);
    await tester.pumpAndSettle();

    expect(repository.calls, contains('remove:business-1'));
    expect(find.text('Chez Awa'), findsNothing);
    expect(find.text('Le Jardin'), findsOneWidget);
  });

  testWidgets('clearing asks for confirmation then empties the list', (tester) async {
    repository.entries = [footprintEntry()];
    final l10n = await pump(tester);

    await tester.tap(find.byKey(FootprintScreen.clearKey));
    await tester.pumpAndSettle();
    expect(find.text(l10n.footprintClearConfirmTitle), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, l10n.footprintClearAction).last);
    await tester.pumpAndSettle();

    expect(repository.calls, contains('clear'));
    expect(find.text(l10n.footprintEmpty), findsOneWidget);
  });
}
