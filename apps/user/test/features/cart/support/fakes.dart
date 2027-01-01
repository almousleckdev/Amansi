import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/cart/data/cart_dto.dart';
import 'package:user_app/features/cart/data/cart_location_dto.dart';
import 'package:user_app/features/cart/data/cart_line_dto.dart';
import 'package:user_app/features/cart/data/cart_repository.dart';

CartDto buildCart({
  List<CartLineDto> lines = const [],
  String locationId = 'loc-1',
  String businessDisplayName = 'Chez Fatou',
  int? savings,
}) {
  final subtotal = lines.fold(
    const MoneyDto(amountMinorUnits: 0, currency: 'XOF'),
    (sum, line) => sum + (line.lineTotal ?? const MoneyDto(amountMinorUnits: 0, currency: 'XOF')),
  );
  return CartDto(
    location: lines.isEmpty
        ? null
        : CartLocationDto(id: locationId, name: 'ACI 2000', businessDisplayName: businessDisplayName),
    lines: lines,
    subtotal: subtotal,
    savings: savings == null ? null : MoneyDto(amountMinorUnits: savings, currency: 'XOF'),
    canOrder: lines.isNotEmpty,
  );
}

CartLineDto buildLine({String id = 'line-1', String productId = 'p-1', int quantity = 1, int unitPrice = 2500}) {
  const currency = 'XOF';
  final price = MoneyDto(amountMinorUnits: unitPrice, currency: currency);
  return CartLineDto(
    id: id,
    productId: productId,
    productName: 'Cheeseburger',
    options: const [],
    quantity: quantity,
    unitPrice: price,
    priceChanged: false,
    lineTotal: price * quantity,
    available: true,
  );
}

class AddItemCall {
  const AddItemCall({
    required this.locationId,
    required this.productId,
    required this.optionIds,
    required this.quantity,
  });

  final String locationId;
  final String productId;
  final List<String> optionIds;
  final int quantity;
}

class FakeCartRepository implements CartRepository {
  CartDto cart = buildCart();
  Exception? fetchError;
  Exception? addError;
  final List<AddItemCall> addCalls = [];
  Duration addLatency = Duration.zero;
  int clearCalls = 0;
  Exception? changeError;
  final Map<String, int> quantityChanges = {};
  final List<String> removedLines = [];

  @override
  Future<CartDto> fetch() async {
    if (fetchError != null) throw fetchError!;
    return cart;
  }

  @override
  Future<CartDto> addItem({
    required String locationId,
    required String productId,
    required List<String> optionIds,
    required int quantity,
  }) async {
    if (addLatency > Duration.zero) await Future<void>.delayed(addLatency);
    addCalls.add(AddItemCall(locationId: locationId, productId: productId, optionIds: optionIds, quantity: quantity));
    if (addError != null) {
      final error = addError!;
      addError = null;
      throw error;
    }
    cart = buildCart(
      lines: [buildLine(productId: productId, quantity: quantity)],
      locationId: locationId,
    );
    return cart;
  }

  @override
  Future<CartDto> changeQuantity(String lineId, int quantity) async {
    if (changeError != null) throw changeError!;
    quantityChanges[lineId] = quantity;
    cart = buildCart(
      lines: [
        for (final line in cart.lines)
          line.id == lineId
              ? buildLine(
                  id: line.id,
                  productId: line.productId,
                  quantity: quantity,
                  unitPrice: line.unitPrice.amountMinorUnits,
                )
              : line,
      ],
    );
    return cart;
  }

  @override
  Future<CartDto> removeLine(String lineId) async {
    if (changeError != null) throw changeError!;
    removedLines.add(lineId);
    cart = buildCart(lines: cart.lines.where((line) => line.id != lineId).toList());
    return cart;
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    cart = buildCart();
  }
}
