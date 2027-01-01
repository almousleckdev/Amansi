import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/widgets/figure_value.dart';
import '../../data/dining_room.dart';

class RoomFiguresCard extends StatelessWidget {
  const RoomFiguresCard({super.key, required this.room});

  final DiningRoom room;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final figures = [
      ('${room.visits.length} / ${room.tables.length}', l10n.tablesTakenCaption),
      (room.dueInCash?.format(l10n.localeName) ?? '0', l10n.cashToCollectCaption),
    ];
    return AmansiSectionCard(
      child: Row(
        spacing: AmansiSpacing.m,
        children: [
          for (final (value, caption) in figures)
            Expanded(
              child: FigureValue(
                value: value,
                caption: caption,
                valueColor: AmansiColors.textPrimary,
                captionColor: AmansiColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
