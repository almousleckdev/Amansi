import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../data/menu_product_dto.dart';
import '../data/option_group_dto.dart';

class ItemSelection {
  ItemSelection(this.product);

  static const maxQuantity = 20;

  final MenuProductDto product;
  final List<String> _selectedOptionIds = [];
  int _quantity = 1;

  int get quantity => _quantity;

  List<String> get selectedOptionIds => List.unmodifiable(_selectedOptionIds);

  bool isSelected(String optionId) => _selectedOptionIds.contains(optionId);

  int selectedCount(OptionGroupDto group) => group.options.where((option) => isSelected(option.id)).length;

  bool canSelectMore(OptionGroupDto group) => selectedCount(group) < group.maxSelections;

  List<OptionGroupDto> get missingRequiredGroups =>
      product.optionGroups.where((group) => group.required && selectedCount(group) < group.minSelections).toList();

  bool get isValid => missingRequiredGroups.isEmpty;

  OptionGroupDto? get mergedSizeGroup {
    for (final group in product.optionGroups) {
      if (group.required && group.isSingleChoice && group.options.length <= 4) return group;
    }
    return null;
  }

  List<OptionGroupDto> get remainingOptionGroups {
    final merged = mergedSizeGroup;
    return product.optionGroups.where((group) => group.id != merged?.id).toList();
  }

  void toggle(OptionGroupDto group, String optionId) {
    if (isSelected(optionId)) {
      _selectedOptionIds.remove(optionId);
      return;
    }
    if (group.isSingleChoice) {
      _selectedOptionIds.removeWhere((id) => group.options.any((option) => option.id == id));
    } else if (!canSelectMore(group)) {
      return;
    }
    _selectedOptionIds.add(optionId);
  }

  void incrementQuantity() {
    if (_quantity < maxQuantity) _quantity++;
  }

  void decrementQuantity() {
    if (_quantity > 1) _quantity--;
  }

  MoneyDto get unitPrice => product.optionGroups
      .expand((group) => group.options)
      .where((option) => isSelected(option.id))
      .fold(product.price, (sum, option) => sum + option.priceDelta);

  MoneyDto get total => unitPrice * _quantity;
}
