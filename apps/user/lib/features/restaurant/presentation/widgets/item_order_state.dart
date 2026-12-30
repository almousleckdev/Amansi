import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/menu_product_dto.dart';
import 'item_order_bar.dart';
import 'item_submission.dart';
import 'item_submit.dart';
import 'option_group_chips.dart';

mixin ItemOrderState<T extends StatefulWidget> on State<T> {
  late final ItemSelection selection = ItemSelection(product);
  bool _submitting = false;
  String? _errorMessage;

  MenuProductDto get product;

  ItemSubmit get onSubmit;

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    ItemSubmission outcome;
    try {
      outcome = await onSubmit(context, selection);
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

  List<Widget> optionGroups(String localeName) => [
    for (final group in product.optionGroups)
      OptionGroupChips(
        group: group,
        selection: selection,
        localeName: localeName,
        onToggle: _submitting ? null : (option) => setState(() => selection.toggle(group, option.id)),
      ),
  ];

  Widget orderBar(String actionLabel) => ItemOrderBar(
    selection: selection,
    actionLabel: actionLabel,
    submitting: _submitting,
    errorMessage: _errorMessage,
    onIncrement: () => setState(selection.incrementQuantity),
    onDecrement: () => setState(selection.decrementQuantity),
    onSubmit: _submit,
  );
}
