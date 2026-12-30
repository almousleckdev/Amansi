import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/menu_product_dto.dart';
import 'item_order_state.dart';
import 'item_submit.dart';

class ChooseOptionsDialog extends StatefulWidget {
  const ChooseOptionsDialog({super.key, required this.product, required this.onSubmit});

  static Future<void> show(BuildContext context, {required MenuProductDto product, required ItemSubmit onSubmit}) =>
      showAmansiContentDialog(
        context: context,
        builder: (_) => ChooseOptionsDialog(product: product, onSubmit: onSubmit),
      );

  final MenuProductDto product;
  final ItemSubmit onSubmit;

  @override
  State<ChooseOptionsDialog> createState() => _ChooseOptionsDialogState();
}

class _ChooseOptionsDialogState extends State<ChooseOptionsDialog> with ItemOrderState {
  static const _photoSize = 64.0;

  @override
  MenuProductDto get product => widget.product;

  @override
  ItemSubmit get onSubmit => widget.onSubmit;

  Widget _header(AppLocalizations l10n, String localeName) => Padding(
    padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.s),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiImageTile(
          url: product.firstImageUrl,
          size: _photoSize,
          placeholder: AmansiIcons.restaurant,
          borderRadius: 12,
        ),
        const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
              ),
              const SizedBox(height: AmansiSpacing.xs),
              AmansiPrice(amount: selection.unitPrice.formatAmount(localeName), symbol: product.price.symbol),
            ],
          ),
        ),
        AmansiIconButton(
          icon: AmansiIcons.close,
          tooltip: l10n.closeAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final chosen = selection.selectedOptionNames;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l10n, localeName),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.m),
            child: Column(spacing: AmansiSpacing.l, children: optionGroups(localeName)),
          ),
        ),
        if (chosen.isNotEmpty)
          Container(
            color: AmansiColors.surfaceMuted,
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
            child: Text(
              l10n.chosenOptionsLabel(chosen.join(', ')),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
          ),
        orderBar(l10n.addToCartAction(selection.total.format(localeName))),
      ],
    );
  }
}
