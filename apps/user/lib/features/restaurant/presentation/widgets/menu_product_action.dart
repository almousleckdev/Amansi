import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../cart/data/cart_line_dto.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../application/item_selection.dart';
import '../../data/menu_product_dto.dart';
import '../actions/add_to_cart.dart';
import 'choose_options_button.dart';
import 'menu_product_tile.dart';

class MenuProductAction extends ConsumerStatefulWidget {
  const MenuProductAction({super.key, required this.locationId, required this.product, required this.onChoose});

  final String locationId;
  final MenuProductDto product;
  final VoidCallback onChoose;

  @override
  ConsumerState<MenuProductAction> createState() => _MenuProductActionState();
}

class _MenuProductActionState extends ConsumerState<MenuProductAction> {
  bool _busy = false;

  CartLineDto? get _line {
    final cart = ref.watch(cartProvider).valueOrNull;
    if (cart == null || cart.location?.id != widget.locationId) return null;
    return cart.lines.where((line) => line.productId == widget.product.id).firstOrNull;
  }

  Future<void> _run(Future<void> Function() change) async {
    setState(() => _busy = true);
    try {
      await change();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final outcome = await addToCart(context, ref, locationId: widget.locationId, productId: widget.product.id);
    final message = outcome.message;
    if (message != null && mounted) showAmansiMessage(context, message, tone: AmansiMessageTone.error);
  }

  Future<void> _change(CartLineDto line, int quantity) {
    final cart = ref.read(cartProvider.notifier);
    return quantity == 0 ? cart.removeLine(line.id) : cart.changeQuantity(line.id, quantity);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.product.optionGroups.isNotEmpty) return ChooseOptionsButton(onPressed: widget.onChoose);
    final line = _line;
    if (line == null) {
      return AmansiAddButton(
        onPressed: _busy ? null : () => _run(_add),
        diameter: MenuProductTile.addButtonSize,
        iconSize: 20,
        accent: true,
      );
    }
    final canAdd = !_busy && line.quantity < ItemSelection.maxQuantity;
    return AmansiQuantityStepper(
      compact: true,
      accent: true,
      quantity: line.quantity,
      onIncrement: canAdd ? () => _run(() => _change(line, line.quantity + 1)) : null,
      onDecrement: _busy ? null : () => _run(() => _change(line, line.quantity - 1)),
    );
  }
}
