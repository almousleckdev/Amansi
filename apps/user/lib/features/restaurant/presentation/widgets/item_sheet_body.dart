import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/restaurant_menu_dto.dart';
import 'option_group_card.dart';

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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiImageGallery(urls: widget.product.images, height: 220),
          if (widget.product.images.isNotEmpty) const SizedBox(height: AmansiSpacing.m),
          Text(widget.product.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          if (widget.product.description != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(widget.product.description!, style: const TextStyle(color: AmansiColors.textMuted)),
          ],
          for (final group in widget.product.optionGroups) ...[
            const SizedBox(height: AmansiSpacing.m),
            OptionGroupCard(
              group: group,
              selection: _selection,
              localeName: localeName,
              onToggle: _submitting ? null : (option) => setState(() => _selection.toggle(group, option.id)),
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
