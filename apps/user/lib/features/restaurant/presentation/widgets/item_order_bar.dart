import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';

class ItemOrderBar extends StatelessWidget {
  const ItemOrderBar({
    super.key,
    required this.selection,
    required this.actionLabel,
    required this.submitting,
    required this.onIncrement,
    required this.onDecrement,
    required this.onSubmit,
    this.errorMessage,
  });

  final ItemSelection selection;
  final String actionLabel;
  final bool submitting;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onSubmit;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final error = errorMessage;
    final missing = selection.missingRequiredGroups;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: Text(error, style: const TextStyle(color: AmansiColors.danger)),
            )
          else if (missing.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: Text(
                AppLocalizations.of(context).itemChooseFirst(missing.map((group) => group.name).join(', ')),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AmansiColors.messageWarning, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          Row(
            children: [
              AmansiQuantityStepper(
                compact: true,
                accent: true,
                quantity: selection.quantity,
                onIncrement: submitting ? null : onIncrement,
                onDecrement: submitting || selection.quantity == 1 ? null : onDecrement,
              ),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: AmansiButton(
                  label: actionLabel,
                  loading: submitting,
                  backgroundColor: AmansiColors.accent,
                  foregroundColor: selection.isValid ? AmansiColors.textPrimary : null,
                  onPressed: selection.isValid ? onSubmit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
