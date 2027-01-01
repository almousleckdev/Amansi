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
  static const _photoSize = 64.0;
  static const _shortScreen = 500.0;
  static const _largestShareOfScreen = 0.8;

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
              AmansiPrice(
                amount: selection.currentUnitPrice.formatAmount(localeName),
                symbol: product.price.symbol,
                formerAmount: product.formerPrice == null ? null : selection.unitPrice.formatAmount(localeName),
              ),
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
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isShort = screenHeight < MediaQuery.textScalerOf(context).scale(_shortScreen);
    final header = _header(l10n, localeName);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: isShort ? screenHeight : screenHeight * _largestShareOfScreen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isShort) header,
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (isShort) header,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AmansiSpacing.m,
                      AmansiSpacing.s,
                      AmansiSpacing.m,
                      AmansiSpacing.m,
                    ),
                    child: Column(spacing: AmansiSpacing.l, children: optionGroups(localeName)),
                  ),
                ],
              ),
            ),
          ),
          if (chosen.isNotEmpty && !isShort) _chosen(l10n, chosen),
          orderBar((widget.actionLabel ?? l10n.addToCartAction)(selection.total.format(localeName))),
        ],
      ),
    );
  }
}
