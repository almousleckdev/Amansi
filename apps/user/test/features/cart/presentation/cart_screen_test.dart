import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/address_dto.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/cart/data/cart_dto.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../addresses/support/fakes.dart';
import '../support/fakes.dart';
import 'package:user_app/features/cart/presentation/widgets/cart_checkout_bar.dart';

Future<FakeCartRepository> _pump(
  WidgetTester tester, {
  CartDto? cart,
  AddressDto? address,
  TargetPlatform platform = TargetPlatform.android,
}) async {
  final repository = FakeCartRepository()..cart = cart ?? buildCart(lines: [buildLine(id: 'l1', quantity: 2), buildLine(id: 'l2')]);
  final addresses = FakeAddressRepository()..addresses = [?address];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cartRepositoryProvider.overrideWithValue(repository),
        addressRepositoryProvider.overrideWithValue(addresses),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CartScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(CartScreen)));

void main() {
  testWidgets('lists every dish with its quantity and price, and the restaurant it comes from', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.cartSubmitTitle), findsOneWidget);
    expect(find.text('Cheeseburger'), findsNWidgets(2));
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('Chez Fatou'), findsOneWidget);
  });

  testWidgets('shows the subtotal and an order button with the total', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    expect(find.text(l10n.cartSubtotalLabel), findsOneWidget);
    expect(find.text(l10n.checkoutAction), findsOneWidget);
    expect(find.descendant(of: find.byType(CartCheckoutBar), matching: find.textContaining('7,500')), findsOneWidget);
  });

  testWidgets('says the cart is empty when there is nothing in it', (tester) async {
    await _pump(tester, cart: buildCart());
    final l10n = _l10n(tester);

    expect(find.text(l10n.cartEmptyMessage), findsOneWidget);
    expect(find.text(l10n.cartClearAction), findsNothing);
    expect(find.text(l10n.checkoutAction), findsNothing);
  });

  testWidgets('the plus button asks for one more of that dish', (tester) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey).first);
    await tester.pumpAndSettle();

    expect(repository.quantityChanges, {'l1': 3});
  });

  testWidgets('the minus button asks for one less, and is off at one', (tester) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey).first);
    await tester.pumpAndSettle();
    expect(repository.quantityChanges, {'l1': 1});
    expect(find.byKey(AmansiQuantityStepper.decrementKey), findsNWidgets(2));
  });

  testWidgets('removing a dish takes it out of the list', (tester) async {
    final repository = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.cartRemoveLine).first);
    await tester.pumpAndSettle();

    expect(repository.removedLines, ['l1']);
    expect(find.text('Cheeseburger'), findsOneWidget);
  });

  testWidgets('removing the last dish shows the empty cart', (tester) async {
    await _pump(tester, cart: buildCart(lines: [buildLine(id: 'l1')]));
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.cartRemoveLine));
    await tester.pumpAndSettle();

    expect(find.text(l10n.cartEmptyMessage), findsOneWidget);
  });

  testWidgets('shows a message and keeps the cart when a change fails', (tester) async {
    final repository = await _pump(tester);
    repository.changeError = const ApiException(kind: ApiErrorKind.network);
    final l10n = _l10n(tester);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey).first);
    await tester.pumpAndSettle();

    expect(find.text(l10n.networkError), findsOneWidget);
    expect(find.text('Cheeseburger'), findsNWidgets(2));
  });

  testWidgets('clearing asks first and then empties the cart', (tester) async {
    final repository = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.cartClearAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.cartClearTitle), findsOneWidget);
    expect(repository.clearCalls, 0);

    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.cartClearAction)));
    await tester.pumpAndSettle();

    expect(repository.clearCalls, 1);
    expect(find.text(l10n.cartEmptyMessage), findsOneWidget);
  });

  testWidgets('keeping the cart when the clear is cancelled', (tester) async {
    final repository = await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.cartClearAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(repository.clearCalls, 0);
    expect(find.text('Cheeseburger'), findsNWidgets(2));
  });

  testWidgets('the order button says ordering is coming soon', (tester) async {
    await _pump(tester);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pump();

    expect(find.text(l10n.checkoutComingSoonMessage), findsOneWidget);
  });

  testWidgets('warns about a dish that is no longer available or whose price changed', (tester) async {
    final unavailable = CartLineDto(
      id: 'l1',
      productId: 'p-1',
      productName: 'Cheeseburger',
      options: const [],
      quantity: 1,
      unitPrice: buildLine().unitPrice,
      priceChanged: false,
      available: false,
    );
    final changed = CartLineDto(
      id: 'l2',
      productId: 'p-2',
      productName: 'Water',
      options: const [],
      quantity: 1,
      unitPrice: buildLine().unitPrice,
      priceChanged: true,
      lineTotal: buildLine().unitPrice,
      available: true,
    );
    await _pump(tester, cart: buildCart(lines: [unavailable, changed]));
    final l10n = _l10n(tester);

    expect(find.text(l10n.cartLineUnavailable), findsOneWidget);
    expect(find.text(l10n.cartLinePriceChanged), findsOneWidget);
  });

  testWidgets('explains why the cart cannot be ordered and turns the order button off', (tester) async {
    final cart = CartDto(
      location: buildCart(lines: [buildLine()]).location,
      lines: [buildLine()],
      subtotal: buildLine().unitPrice,
      canOrder: false,
      cannotOrderReason: 'LOCATION_CLOSED',
    );
    await _pump(tester, cart: cart);
    final l10n = _l10n(tester);

    expect(find.text(l10n.reasonLocationClosedMessage), findsOneWidget);
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pump();
    expect(find.text(l10n.checkoutComingSoonMessage), findsNothing);
  });

  group('delivery address', () {
    testWidgets('asks for an address when none is saved, and opens the addresses to add one', (tester) async {
      await _pump(tester);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.cartAddDeliveryAddress));
      await tester.pumpAndSettle();

      expect(find.byType(AddressListScreen), findsOneWidget);
    });

    testWidgets('shows the selected address, the recipient with their title and the masked number', (tester) async {
      await _pump(
        tester,
        address: buildAddress(
          landmark: 'blue gate',
          city: 'Bamako',
          recipientName: 'Awa',
          recipientGender: RecipientGender.female,
          recipientPhone: '+22370000001',
          isDefault: true,
        ),
      );
      final l10n = _l10n(tester);

      expect(find.text('blue gate, Bamako'), findsOneWidget);
      expect(find.textContaining('Awa (Mrs.)'), findsOneWidget);
      expect(find.textContaining('70****01'), findsOneWidget);
      expect(find.text(l10n.cartAddDeliveryAddress), findsNothing);
      expect(find.textContaining('+223'), findsNothing);
    });

    testWidgets('tapping the address opens the saved addresses to change it', (tester) async {
      await _pump(tester, address: buildAddress(isDefault: true));

      await tester.tap(find.text('blue gate near Total station'));
      await tester.pumpAndSettle();

      expect(find.byType(AddressListScreen), findsOneWidget);
    });

    testWidgets('says the order is delivered now', (tester) async {
      await _pump(tester);
      final l10n = _l10n(tester);

      expect(find.text(l10n.cartDeliverNow), findsOneWidget);
      expect(find.text(l10n.cartDeliverNowHint), findsOneWidget);
    });
  });

  testWidgets('each dish shows its picture, or a placeholder when it has none', (tester) async {
    final withImage = CartLineDto(
      id: 'l1',
      productId: 'p-1',
      productName: 'Cheeseburger',
      imageUrl: 'https://img.test/burger.png',
      options: const [],
      quantity: 1,
      unitPrice: buildLine().unitPrice,
      priceChanged: false,
      lineTotal: buildLine().unitPrice,
      available: true,
    );
    await _pump(tester, cart: buildCart(lines: [withImage, buildLine(id: 'l2')]));

    final tiles = tester.widgetList<AmansiImageTile>(find.byType(AmansiImageTile)).toList();
    expect(tiles.map((tile) => tile.url), ['https://img.test/burger.png', null]);
  });

  testWidgets('the total sits in a dark pill and the order button is a green segment flush with its end', (tester) async {
    await _pump(tester);

    final pill = tester.widget<Container>(find.descendant(of: find.byType(CartCheckoutBar), matching: find.byType(Container)).first);
    expect(pill.color, AmansiColors.primary);
    final segment = tester.widget<Container>(find.descendant(of: find.byKey(CartCheckoutBar.actionKey), matching: find.byType(Container)).first);
    expect(segment.color, AmansiColors.success);
    expect(tester.getSize(find.byType(CartCheckoutBar)).height, CartCheckoutBar.height);
    final bar = tester.getRect(find.byType(CartCheckoutBar));
    final action = tester.getRect(find.byKey(CartCheckoutBar.actionKey));
    expect(action.right, bar.right);
    expect(action.height, bar.height);
  });

  testWidgets('the order button is dimmed when the cart cannot be ordered', (tester) async {
    final cart = CartDto(
      location: buildCart(lines: [buildLine()]).location,
      lines: [buildLine()],
      subtotal: buildLine().unitPrice,
      canOrder: false,
      cannotOrderReason: 'LOCATION_CLOSED',
    );
    await _pump(tester, cart: cart);

    final segment = tester.widget<Container>(find.descendant(of: find.byKey(CartCheckoutBar.actionKey), matching: find.byType(Container)).first);
    expect(segment.color, AmansiColors.primarySoft);
  });

  testWidgets('uses Material controls on Android', (tester) async {
    await _pump(tester);

    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('uses a Cupertino dialog on iOS when clearing', (tester) async {
    await _pump(tester, platform: TargetPlatform.iOS);

    await tester.tap(find.text(_l10n(tester).cartClearAction));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
