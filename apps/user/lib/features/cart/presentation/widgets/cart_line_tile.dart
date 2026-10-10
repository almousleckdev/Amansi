import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/cart_line_dto.dart';

class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.line,
    required this.localeName,
    required this.busy,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  static const imageSize = 56.0;

  final CartLineDto line;
  final String localeName;
  final bool busy;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = line.lineTotal ?? (line.unitPrice * line.quantity);
    final warning = !line.available
        ? l10n.cartLineUnavailable
        : line.priceChanged
        ? l10n.cartLinePriceChanged
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiImageTile(url: line.imageUrl, size: imageSize, placeholder: AmansiIcons.restaurant),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                if (line.options.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      line.options.map((option) => option.name).join(', '),
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                    ),
                  ),
                if (warning != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(warning, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
                  ),
                AmansiTappable(
                  onTap: busy ? null : onRemove,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
                    child: Text(
                      l10n.cartRemoveLine,
                      style: const TextStyle(
                        color: AmansiColors.textMuted,
                        fontSize: 13,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(total.format(localeName), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: AmansiSpacing.xs),
              AmansiQuantityStepper(
                compact: true,
                quantity: line.quantity,
                onIncrement: busy ? null : () => onQuantityChanged(line.quantity + 1),
                onDecrement: busy || line.quantity <= 1 ? null : () => onQuantityChanged(line.quantity - 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
