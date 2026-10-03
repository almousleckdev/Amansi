import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../application/item_selection.dart';
import '../../data/restaurant_menu_dto.dart';

Future<void> showItemSheet({
  required BuildContext context,
  required String locationId,
  required MenuProductDto product,
}) {
  return showAmansiModalSheet<void>(
    context: context,
    builder: (_) => ItemSheet(locationId: locationId, product: product),
  );
}

class ItemSheet extends ConsumerStatefulWidget {
  const ItemSheet({super.key, required this.locationId, required this.product});

  final String locationId;
  final MenuProductDto product;

  @override
  ConsumerState<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<ItemSheet> {
  late final ItemSelection _selection = ItemSelection(widget.product);
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _add({bool replaceCart = false}) async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    final cart = ref.read(cartProvider.notifier);
    try {
      if (replaceCart) await cart.clear();
      await cart.addItem(
        locationId: widget.locationId,
        productId: widget.product.id,
        optionIds: _selection.selectedOptionIds,
        quantity: _selection.quantity,
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      await _handleFailure(error);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = AppLocalizations.of(context).errorGeneric;
      });
    }
  }

  Future<void> _handleFailure(ApiException error) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (error.code == 'CONFLICT') {
      final confirmed = await showAmansiConfirmationDialog(
        context: context,
        title: l10n.switchRestaurantTitle,
        content: l10n.switchRestaurantMessage,
        confirmText: l10n.switchRestaurantConfirm,
        cancelText: l10n.cancelAction,
        isDestructive: true,
      );
      if (!mounted) return;
      if (confirmed) return _add(replaceCart: true);
      setState(() => _submitting = false);
      return;
    }
    setState(() {
      _submitting = false;
      _errorMessage = error.code == 'DOMAIN_RULE_VIOLATED'
          ? l10n.addToCartUnavailableMessage
          : localizeApiError(context, error);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final imageUrl = widget.product.firstImageUrl;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover),
            ),
          const SizedBox(height: AmansiSpacing.m),
          Text(widget.product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          if (widget.product.description != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(widget.product.description!, style: const TextStyle(color: AmansiColors.textMuted)),
          ],
          for (final group in widget.product.optionGroups) ...[
            const SizedBox(height: AmansiSpacing.m),
            _OptionGroupHeader(group: group),
            for (final option in group.options)
              AmansiSelectionTile(
                title: option.name,
                trailingText: option.priceDelta.amountMinorUnits > 0
                    ? l10n.priceDeltaLabel(option.priceDelta.format(localeName))
                    : null,
                selected: _selection.isSelected(option.id),
                multiple: !group.isSingleChoice,
                onChanged: _submitting
                    ? null
                    : () => setState(() => _selection.toggle(group, option.id)),
              ),
          ],
          const SizedBox(height: AmansiSpacing.m),
          Center(
            child: AmansiQuantityStepper(
              quantity: _selection.quantity,
              onIncrement: _submitting ? null : () => setState(_selection.incrementQuantity),
              onDecrement: _submitting ? null : () => setState(_selection.decrementQuantity),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(_errorMessage!, style: const TextStyle(color: AmansiColors.danger)),
          ],
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              label: l10n.addToCartAction(_selection.total.format(localeName)),
              loading: _submitting,
              onPressed: _selection.isValid ? _add : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionGroupHeader extends StatelessWidget {
  const _OptionGroupHeader({required this.group});

  final OptionGroupDto group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hints = [
      group.required ? l10n.requiredOptionLabel : l10n.optionalOptionLabel,
      if (group.maxSelections > 1) l10n.chooseUpToLabel(group.maxSelections),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(group.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        Text(hints.join(' · '), style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
      ],
    );
  }
}
