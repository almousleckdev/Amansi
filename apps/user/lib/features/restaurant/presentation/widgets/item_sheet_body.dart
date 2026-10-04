import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/restaurant_menu_dto.dart';

class ItemSubmission {
  const ItemSubmission.added()
      : closes = true,
        message = null;

  const ItemSubmission.cancelled()
      : closes = false,
        message = null;

  const ItemSubmission.failed(String this.message) : closes = false;

  final bool closes;
  final String? message;
}

typedef ItemSubmit = Future<ItemSubmission> Function(BuildContext context, ItemSelection selection);

class ItemSheetBody extends StatefulWidget {
  const ItemSheetBody({super.key, required this.product, required this.actionLabel, required this.onSubmit});

  final MenuProductDto product;
  final String Function(AppLocalizations l10n, String total) actionLabel;
  final ItemSubmit onSubmit;

  @override
  State<ItemSheetBody> createState() => _ItemSheetBodyState();
}

class _ItemSheetBodyState extends State<ItemSheetBody> {
  late final ItemSelection _selection = ItemSelection(widget.product);
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    ItemSubmission outcome;
    try {
      outcome = await widget.onSubmit(context, _selection);
    } catch (_) {
      if (!mounted) return;
      outcome = ItemSubmission.failed(AppLocalizations.of(context).errorGeneric);
    }
    if (!mounted) return;
    if (outcome.closes) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _errorMessage = outcome.message;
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
                onChanged: _submitting ? null : () => setState(() => _selection.toggle(group, option.id)),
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
              label: widget.actionLabel(l10n, _selection.total.format(localeName)),
              loading: _submitting,
              onPressed: _selection.isValid ? _submit : null,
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
