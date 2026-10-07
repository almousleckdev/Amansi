import '../../../core/money/money_dto.dart';
import '../../restaurant/application/item_selection.dart';

class DraftDish {
  const DraftDish({
    required this.productId,
    required this.productName,
    required this.optionIds,
    required this.optionNames,
    required this.quantity,
    required this.unitPrice,
  });

  factory DraftDish.fromSelection(ItemSelection selection) {
    final chosen = selection.product.optionGroups
        .expand((group) => group.options)
        .where((option) => selection.isSelected(option.id));
    return DraftDish(
      productId: selection.product.id,
      productName: selection.product.name,
      optionIds: chosen.map((option) => option.id).toList(),
      optionNames: chosen.map((option) => option.name).toList(),
      quantity: selection.quantity,
      unitPrice: selection.unitPrice,
    );
  }

  static const maxQuantity = 20;

  final String productId;
  final String productName;
  final List<String> optionIds;
  final List<String> optionNames;
  final int quantity;
  final MoneyDto unitPrice;

  MoneyDto get lineTotal => unitPrice * quantity;

  bool sameChoiceAs(DraftDish other) =>
      productId == other.productId && _sameOptions(optionIds, other.optionIds);

  DraftDish withQuantity(int newQuantity) => DraftDish(
        productId: productId,
        productName: productName,
        optionIds: optionIds,
        optionNames: optionNames,
        quantity: newQuantity.clamp(1, maxQuantity),
        unitPrice: unitPrice,
      );

  static bool _sameOptions(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);
}
