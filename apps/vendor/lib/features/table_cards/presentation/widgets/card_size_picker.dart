import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/card_size.dart';
import 'outlined_choice.dart';
import 'sheet_drawing.dart';

class CardSizePicker extends StatelessWidget {
  const CardSizePicker({super.key, required this.size, required this.onChanged});

  final CardSize size;
  final ValueChanged<CardSize> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String nameOf(CardSize size) => switch (size) {
      CardSize.large => l10n.cardSizeLarge,
      CardSize.medium => l10n.cardSizeMedium,
      CardSize.small => l10n.cardSizeSmall,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s,
        children: [
          for (final choice in CardSize.values)
            Expanded(
              child: OutlinedChoice(
                label: '${nameOf(choice)}, ${l10n.cardsPerPage(choice.perPage)}',
                selected: choice == size,
                onTap: () => onChanged(choice),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AmansiSpacing.xs,
                  children: [
                    SheetDrawing(
                      cardsAcross: choice.cardsAcross,
                      color: choice == size ? AmansiColors.primary : AmansiColors.textMuted,
                    ),
                    Text(
                      nameOf(choice),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      l10n.cardsPerPage(choice.perPage),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
