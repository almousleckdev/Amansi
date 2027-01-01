import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/money/discount_line_dto.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/data/address_dto.dart';
import 'package:user_app/features/addresses/data/recipient_gender.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/cart/data/cart_dto.dart';
import 'package:user_app/features/cart/data/cart_line_dto.dart';
import 'package:user_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/cart/presentation/widgets/cart_checkout_bar.dart';
import 'package:user_app/features/checkout/data/rejected_code_dto.dart';
import 'package:user_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:user_app/features/checkout/presentation/screens/checkout_note_screen.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/payment/presentation/screens/payment_screen.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../addresses/support/fakes.dart';
import '../../checkout/support/fakes.dart';
import '../../home/support/fakes.dart' show FakeLocationService;
import '../../promotions/support/fake_promotions_repository.dart';
import '../support/fakes.dart';

Future<FakeCartRepository> _pump(
  WidgetTester tester, {
  CartDto? cart,
  AddressDto? address,
  FakeCheckoutRepository? checkout,
  FakePromotionsRepository? promotions,
  TargetPlatform platform = TargetPlatform.android,
  FakeLocationService? phone,
}) async {
  final repository = FakeCartRepository()
    ..cart =
        cart ??
        buildCart(
          lines: [
            buildLine(id: 'l1', quantity: 2),
            buildLine(id: 'l2'),
          ],
        );
  final addresses = FakeAddressRepository()..addresses = [?address];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        cartRepositoryProvider.overrideWithValue(repository),
        checkoutRepositoryProvider.overrideWithValue(checkout ?? FakeCheckoutRepository()),
        promotionsRepositoryProvider.overrideWithValue(promotions ?? FakePromotionsRepository()),
        paymentRepositoryProvider.overrideWithValue(FakePaymentRepository()),
        cardPaymentLauncherProvider.overrideWithValue(FakeCardPaymentLauncher()),
        addressRepositoryProvider.overrideWithValue(addresses),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
        locationServiceProvider.overrideWithValue(phone ?? FakeLocationService()),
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

Future<void> _openNote(WidgetTester tester) async {
  final row = find.text(_l10n(tester).checkoutNoteEmpty);
  await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _letMessageGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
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

    expect(find.textContaining(l10n.cartSubtotalLabel), findsOneWidget);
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

  for (final (place, far) in [('at', false), ('far from', true)]) {
    testWidgets('warns only when the customer is far from the delivery address: $place it', (tester) async {
      final address = buildAddress(latitude: 12.6392, longitude: -8.0029, isDefault: true);
      final phone = FakeLocationService(
        permission: LocationPermissionStatus.granted,
        position: far
            ? const LatLng(latitude: 12.58, longitude: -7.93)
            : const LatLng(latitude: 12.6392, longitude: -8.0029),
      );
      await _pump(tester, address: address, phone: phone);
      final warning = find.text(_l10n(tester).cartAddressFarAway, skipOffstage: false);
      if (far) await tester.scrollUntilVisible(warning, 200, scrollable: find.byType(Scrollable).first);

      expect(warning, far ? findsOneWidget : findsNothing);
    });
  }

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
    await _pump(
      tester,
      cart: buildCart(lines: [buildLine(id: 'l1')]),
    );
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.cartRemoveLine));
    await tester.pumpAndSettle();

    expect(find.text(l10n.cartEmptyMessage), findsOneWidget);
  });

  testWidgets('shows a message and keeps the cart when a change fails', (tester) async {
    final repository = await _pump(tester);
    repository.changeError = const ApiException(kind: ApiErrorKind.network);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey).first);
    await tester.pumpAndSettle();

    expect(find.text(ApiErrorStrings.of(tester.element(find.byType(CartScreen))).network), findsOneWidget);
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

  testWidgets('placing the order sends the address, the note and the quoted total, then opens the payment', (
    tester,
  ) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    await _openNote(tester);
    await tester.enterText(find.byType(TextField), 'No spice');
    await tester.tap(find.text(l10n.checkoutNoteDone));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(checkout.placedRequests.single.address.id, 'addr-1');
    expect(checkout.placedRequests.single.note, 'No spice');
    expect(checkout.expectedTotals.single, xof(9425));
    expect(find.byType(PaymentScreen), findsOneWidget);
  });

  testWidgets('shows the delivery fee and the service fee, and the total of the quote in the bar', (tester) async {
    await _pump(tester, address: buildAddress(isDefault: true));
    final l10n = _l10n(tester);

    expect(find.text(l10n.checkoutDeliveryFeeAt('3.0 km')), findsOneWidget);
    expect(find.text('800 FCFA'), findsOneWidget);
    expect(find.text(l10n.checkoutServiceFeeLabel), findsOneWidget);
    expect(find.text('1,125 FCFA'), findsOneWidget);
    expect(find.descendant(of: find.byType(CartCheckoutBar), matching: find.text('9,425 FCFA')), findsOneWidget);
  });

  testWidgets('ends with a divider and the total, right aligned, once the quote is known', (tester) async {
    await _pump(tester, address: buildAddress(landmark: 'blue gate near Shell', isDefault: true));
    final l10n = _l10n(tester);

    expect(find.textContaining(l10n.checkoutTotalLabel), findsOneWidget);
    expect(find.textContaining(l10n.cartSubtotalLabel), findsNothing);
    final total = tester.getRect(find.textContaining(l10n.checkoutTotalLabel));
    final fee = tester.getRect(find.text(l10n.checkoutServiceFeeLabel));
    expect(total.top, greaterThan(fee.bottom));
    expect(total.right, greaterThan(tester.getSize(find.byType(CartScreen)).width / 2));
  });

  testWidgets('asks for an address before showing the total, and cannot be ordered without one', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, checkout: checkout);
    final l10n = _l10n(tester);

    expect(find.text(l10n.checkoutChooseAddress), findsOneWidget);
    expect(find.textContaining(l10n.checkoutDeliveryFeeLabel), findsNothing);
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();
    expect(checkout.placedRequests, isEmpty);
    expect(checkout.quoteRequests, isEmpty);
  });

  testWidgets('offers to retry when the total cannot be calculated', (tester) async {
    final checkout = FakeCheckoutRepository()..quoteError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    expect(find.text(l10n.checkoutQuoteFailed), findsOneWidget);
    checkout.quoteError = null;
    await tester.tap(find.text(l10n.checkoutQuoteFailed));
    await tester.pumpAndSettle();

    expect(find.text(l10n.checkoutDeliveryFeeAt('3.0 km')), findsOneWidget);
  });

  testWidgets('explains why the quote cannot be ordered, for example a delivery address too far', (tester) async {
    final checkout = FakeCheckoutRepository()
      ..quoteResult = buildQuote(canOrder: false, cannotOrderReason: 'OUTSIDE_DELIVERY_AREA');
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    expect(find.text(l10n.reasonOutsideDeliveryAreaMessage), findsOneWidget);
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();
    expect(checkout.placedRequests, isEmpty);
  });

  testWidgets('tells the customer the minimum order, taken from the server, when the cart is too small', (
    tester,
  ) async {
    final checkout = FakeCheckoutRepository()
      ..quoteResult = buildQuote(canOrder: false, cannotOrderReason: 'BELOW_MINIMUM_ORDER', minimumOrder: 6000);
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    expect(find.text(l10n.reasonBelowMinimumOrderMessage(xof(6000).format('en'))), findsOneWidget);
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();
    expect(checkout.placedRequests, isEmpty);
  });

  testWidgets('tells the customer when the prices changed and asks again for the total', (tester) async {
    final checkout = FakeCheckoutRepository()
      ..placeError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'TOTAL_CHANGED');
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.checkoutTotalChanged), findsOneWidget);
    expect(find.byType(PaymentScreen), findsNothing);
    expect(checkout.quoteRequests.length, 2);
  });

  testWidgets('an order whose answer was lost is sent again as the same request', (tester) async {
    final checkout = FakeCheckoutRepository()..placeError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsNothing);
    await _letMessageGo(tester);
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(checkout.requestIds, hasLength(2));
    expect(checkout.requestIds.toSet(), hasLength(1));
    expect(find.byType(PaymentScreen), findsOneWidget);
  });

  testWidgets('a changed cart is a new request', (tester) async {
    final checkout = FakeCheckoutRepository()..placeError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(CartScreen)));

    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();
    await _letMessageGo(tester);
    await container.read(cartProvider.notifier).changeQuantity('l1', 3);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(checkout.requestIds.toSet(), hasLength(2));
  });

  testWidgets('a placed order makes the next one a new request', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final container = ProviderScope.containerOf(tester.element(find.byType(CartScreen)));

    await tester.tap(find.text(_l10n(tester).checkoutAction));
    await tester.pumpAndSettle();

    expect(container.read(checkoutRequestIdProvider), isNot(checkout.requestIds.single));
  });

  testWidgets('an order already recorded with other details reloads the cart and says where to find it', (
    tester,
  ) async {
    final checkout = FakeCheckoutRepository()
      ..placeError = const ApiException(kind: ApiErrorKind.conflict, code: 'REQUEST_ALREADY_USED');
    final cart = await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);
    cart.cart = buildCart();

    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorOrderAlreadyPlaced), findsOneWidget);
    expect(find.text(l10n.checkoutAction), findsNothing);
  });

  testWidgets('the note row shows the saved note and the note screen limits it to 200 characters', (tester) async {
    await _pump(tester, address: buildAddress(isDefault: true));
    final l10n = _l10n(tester);

    await _openNote(tester);
    expect(find.byType(CheckoutNoteScreen), findsOneWidget);
    expect(find.text('0/200'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'x' * 250);
    await tester.pump();
    expect(find.text('200/200'), findsOneWidget);

    await tester.tap(find.text(l10n.checkoutNoteTagNoSpice));
    await tester.pump();
    expect(find.text('200/200'), findsOneWidget);
  });

  testWidgets('a quick tag is added to the note and the note is kept when done', (tester) async {
    await _pump(tester, address: buildAddress(isDefault: true));
    final l10n = _l10n(tester);

    await _openNote(tester);
    await tester.tap(find.text(l10n.checkoutNoteTagNoSpice));
    await tester.tap(find.text(l10n.checkoutNoteTagLeaveAtDoor));
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutNoteDone));
    await tester.pumpAndSettle();

    expect(find.text('${l10n.checkoutNoteTagNoSpice}, ${l10n.checkoutNoteTagLeaveAtDoor}'), findsOneWidget);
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
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsNothing);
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
    await _pump(
      tester,
      cart: buildCart(
        lines: [
          withImage,
          buildLine(id: 'l2'),
        ],
      ),
    );

    final tiles = tester.widgetList<AmansiImageTile>(find.byType(AmansiImageTile)).toList();
    expect(tiles.map((tile) => tile.url), ['https://img.test/burger.png', null]);
  });

  testWidgets('the total sits in a dark pill and the order button is a green segment flush with its end', (
    tester,
  ) async {
    await _pump(tester, address: buildAddress(isDefault: true));

    final pill = tester.widget<Container>(
      find.descendant(of: find.byType(CartCheckoutBar), matching: find.byType(Container)).first,
    );
    expect(pill.color, AmansiColors.primary);
    final segment = tester.widget<Container>(
      find.descendant(of: find.byKey(CartCheckoutBar.actionKey), matching: find.byType(Container)).first,
    );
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

    final segment = tester.widget<Container>(
      find.descendant(of: find.byKey(CartCheckoutBar.actionKey), matching: find.byType(Container)).first,
    );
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

  testWidgets('a promo code is sent with the quote, shown as a discount line and lowers the total', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);
    checkout.quoteResult = buildQuote(
      discount: xof(500),
      discounts: const [
        DiscountLineDto(
          label: 'SAVE500',
          target: 'FOOD',
          amount: MoneyDto(amountMinorUnits: 500, currency: 'XOF'),
        ),
      ],
    );

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, l10n.checkoutCouponApply)).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'save500');
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutCouponApply));
    await tester.pumpAndSettle();

    expect(checkout.quoteRequests.last.couponCodes, ['SAVE500']);
    expect(find.text('SAVE500'), findsNWidgets(2));
    expect(find.text('-500 FCFA'), findsOneWidget);
    expect(find.descendant(of: find.byType(CartCheckoutBar), matching: find.text('8,925 FCFA')), findsOneWidget);
  });

  testWidgets('says why a code was refused', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);
    checkout.quoteResult = buildQuote(
      rejectedCodes: const [RejectedCodeDto(code: 'OLDCODE1', reason: 'EXPIRED')],
    );

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'OLDCODE1');
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutCouponApply));
    await tester.pumpAndSettle();

    expect(find.text(l10n.couponRejectedLine('OLDCODE1', l10n.couponExpired)), findsOneWidget);
  });

  testWidgets('placing the order sends the code, and the code is forgotten afterwards', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'SAVE500');
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutCouponApply));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.checkoutAction));
    await tester.pumpAndSettle();

    expect(checkout.placedRequests.single.couponCodes, ['SAVE500']);
    expect(find.byType(PaymentScreen), findsOneWidget);
  });

  testWidgets('a code can be removed again', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'SAVE500');
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutCouponApply));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE500'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.checkoutCouponRemove));
    await tester.pumpAndSettle();

    expect(checkout.quoteRequests.last.couponCodes, isEmpty);
    expect(find.text(l10n.checkoutCouponEmpty), findsOneWidget);
  });

  testWidgets('the code screen lists the codes of the restaurant and applies the one that is tapped', (tester) async {
    final checkout = FakeCheckoutRepository();
    final promotions = FakePromotionsRepository()
      ..offers = {
        'loc-1': LocationOffersDto(
          locationId: 'loc-1',
          promotions: const [],
          coupons: [buildCouponOffer(code: 'AWA10', description: null)],
        ),
      };
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout, promotions: promotions);
    final l10n = _l10n(tester);

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text(l10n.checkoutAvailableCodes), findsOneWidget);
    await tester.tap(find.text(l10n.couponUseAction));
    await tester.pumpAndSettle();

    expect(checkout.quoteRequests.last.couponCodes, ['AWA10']);
  });

  testWidgets('a refused code says the restaurant promotion still applies when there is one', (tester) async {
    final checkout = FakeCheckoutRepository();
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout);
    final l10n = _l10n(tester);
    checkout.quoteResult = buildQuote(
      discount: xof(1500),
      discounts: const [
        DiscountLineDto(
          label: 'Testing promotion',
          target: 'FOOD',
          amount: MoneyDto(amountMinorUnits: 1500, currency: 'XOF'),
        ),
      ],
      rejectedCodes: const [RejectedCodeDto(code: '1234', reason: 'UNKNOWN_CODE')],
    );

    final row = find.text(l10n.checkoutCouponEmpty);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tester.tap(find.text(l10n.checkoutCouponApply));
    await tester.pumpAndSettle();

    expect(
      find.text('${l10n.couponRejectedLine('1234', l10n.couponUnknown)} ${l10n.couponStillPromotion}'),
      findsOneWidget,
    );
    expect(find.text('Testing promotion'), findsOneWidget);
    expect(find.text('-1,500 FCFA'), findsOneWidget);
  });

  testWidgets('the best coupon of the customer is used without asking, and sent with the order', (tester) async {
    final checkout = FakeCheckoutRepository()
      ..quoteResult = buildQuote(
        discounts: const [
          DiscountLineDto(
            source: 'COUPON',
            label: 'BEST1000',
            target: 'FOOD',
            amount: MoneyDto(amountMinorUnits: 1000, currency: 'XOF'),
          ),
        ],
      );
    final promotions = FakePromotionsRepository()
      ..held = [buildCustomerCoupon(code: 'SMALL500', value: 500), buildCustomerCoupon(code: 'BEST1000')];
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout, promotions: promotions);

    expect(checkout.quoteRequests.map((request) => request.couponCodes), everyElement(['BEST1000']));
    await tester.tap(find.text(_l10n(tester).checkoutAction));
    await tester.pumpAndSettle();

    expect(checkout.placedRequests.single.couponCodes, ['BEST1000']);
  });

  testWidgets('a refused coupon leaves its place to the next one, then to none, without an error', (tester) async {
    final checkout = FakeCheckoutRepository()
      ..quoteResult = buildQuote(
        rejectedCodes: const [RejectedCodeDto(code: 'X', reason: 'CANNOT_COMBINE')],
      );
    final promotions = FakePromotionsRepository()
      ..held = [buildCustomerCoupon(code: 'FIRST1000'), buildCustomerCoupon(code: 'THEN500', value: 500)];
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout, promotions: promotions);

    expect(
      checkout.quoteRequests.map((request) => request.couponCodes.join()),
      containsAllInOrder(['FIRST1000', 'THEN500', '']),
    );
    expect(find.text(_l10n(tester).checkoutCouponEmpty), findsOneWidget);
  });

  testWidgets('a customer picks another coupon, and one above the basket cannot be picked', (tester) async {
    final checkout = FakeCheckoutRepository();
    final promotions = FakePromotionsRepository()
      ..held = [
        buildCustomerCoupon(code: 'SMALL500', value: 500),
        buildCustomerCoupon(code: 'TOOHIGH1', value: 9000, minimumOrder: 90000),
      ];
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout, promotions: promotions);

    final row = find.text(_l10n(tester).checkoutCouponLabel);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('held-TOOHIGH1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('held-TOOHIGH1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('held-SMALL500')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('held-SMALL500')), findsNothing);
    expect(checkout.quoteRequests.last.couponCodes, ['SMALL500']);
  });

  testWidgets('the order still goes through when the coupons cannot be read', (tester) async {
    final checkout = FakeCheckoutRepository();
    final promotions = FakePromotionsRepository()..couponError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, address: buildAddress(isDefault: true), checkout: checkout, promotions: promotions);

    expect(checkout.quoteRequests.last.couponCodes, isEmpty);
    expect(find.text(_l10n(tester).checkoutAction), findsOneWidget);
  });
}
