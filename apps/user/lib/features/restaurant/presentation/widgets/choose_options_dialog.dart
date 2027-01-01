import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/menu_product_dto.dart';
import 'item_order_state.dart';
import 'item_submit.dart';

class ChooseOptionsDialog extends StatefulWidget {
  const ChooseOptionsDialog({super.key, required this.product, required this.onSubmit, this.actionLabel});

  static Future<void> show(
    BuildContext context, {
    required MenuProductDto product,
    required ItemSubmit onSubmit,
    String Function(String price)? actionLabel,
  }) => showAmansiContentDialog(
    context: context,
    builder: (_) => ChooseOptionsDialog(product: product, onSubmit: onSubmit, actionLabel: actionLabel),
  );

  final MenuProductDto product;
  final ItemSubmit onSubmit;
  final String Function(String price)? actionLabel;

  @override
  State<ChooseOptionsDialog> createState() => _ChooseOptionsDialogState();
}

class _ChooseOptionsDialogState extends State<ChooseOptionsDialog> with ItemOrderState {
  @override
  MenuProductDto get product => widget.product;

  @override
  ItemSubmit get onSubmit => widget.onSubmit;

  Widget _chosen(AppLocalizations l10n, List<String> names) => Container(
    color: AmansiColors.surfaceMuted,
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
    child: Text(
      l10n.chosenOptionsLabel(names.join(', ')),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final chosen = selection.selectedOptionNames;
    return AmansiChoiceDialog(
      title: product.name,
      imageUrl: product.firstImageUrl,
      detail: AmansiPrice(
        amount: selection.currentUnitPrice.formatAmount(localeName),
        symbol: product.price.symbol,
        formerAmount: product.formerPrice == null ? null : selection.unitPrice.formatAmount(localeName),
      ),
      body: Column(spacing: AmansiSpacing.l, children: optionGroups(localeName)),
      summary: chosen.isEmpty ? null : _chosen(l10n, chosen),
      footer: orderBar((widget.actionLabel ?? l10n.addToCartAction)(selection.total.format(localeName))),
    );
  }
}
