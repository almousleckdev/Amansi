import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import 'booking_field_tag.dart';

class BookingDishesSection extends StatelessWidget {
  const BookingDishesSection({super.key, required this.dishes, required this.onAdd, required this.onRemove});

  final List<DraftDish> dishes;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final total = dishes.isEmpty
        ? null
        : dishes.map((dish) => dish.lineTotal).reduce((sum, line) => sum + line);
    return AmansiSectionCard(
      title: l10n.bookingDishesTitle,
      subtitle: l10n.bookingDishesHint,
      trailing: const BookingFieldTag(isRequired: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < dishes.length; index++) ...[
            _DishRow(
              dish: dishes[index],
              localeName: localeName,
              removeLabel: l10n.bookingRemoveDishAction,
              onRemove: () => onRemove(index),
            ),
            const AmansiDivider(),
          ],
          const SizedBox(height: AmansiSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.bookingAddDishAction, secondary: true, onPressed: onAdd),
          ),
          if (total != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            Row(
              children: [
                Expanded(
                  child: Text(l10n.bookingEstimatedTotal, style: const TextStyle(color: AmansiColors.textMuted)),
                ),
                Text(total.format(localeName), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.localeName,
    required this.removeLabel,
    required this.onRemove,
  });

  final DraftDish dish;
  final String localeName;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${dish.quantity} × ${dish.productName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                if (dish.optionNames.isNotEmpty)
                  Text(
                    dish.optionNames.join(', '),
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(dish.lineTotal.format(localeName)),
          AmansiIconButton(
            icon: AmansiIcons.delete,
            color: AmansiColors.danger,
            size: 20,
            tooltip: removeLabel,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
