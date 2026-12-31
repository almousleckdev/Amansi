import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_table.dart';
import '../../data/table_choice.dart';
import '../table_words.dart';

class TableChoiceSheet extends StatefulWidget {
  const TableChoiceSheet({super.key, required this.choices, required this.selected, required this.guests});

  static const _listShare = 0.5;

  final List<TableChoice> choices;
  final List<BookingTable> selected;
  final int guests;

  @override
  State<TableChoiceSheet> createState() => _TableChoiceSheetState();
}

class _TableChoiceSheetState extends State<TableChoiceSheet> {
  late final _ids = {
    for (final table in widget.selected)
      if (widget.choices.any((choice) => choice.free && choice.table.id == table.id)) table.id,
  };

  List<BookingTable> get _chosen => [
    for (final choice in widget.choices)
      if (_ids.contains(choice.table.id)) choice.table,
  ];

  void _toggle(String id) => setState(() => _ids.remove(id) || _ids.add(id));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = _chosen;
    final seats = chosen.seats;
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.chooseTablesTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.chosenPlaces(seats, BookingStrings.of(context).guests(widget.guests)),
            style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
          ),
          const SizedBox(height: AmansiSpacing.s),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * TableChoiceSheet._listShare),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final choice in widget.choices)
                  AmansiSelectionTile(
                    key: ValueKey(choice.table.id),
                    title: '${choice.table.label(l10n)} · ${choice.table.places(l10n)}',
                    trailingText: choice.free ? null : l10n.tableTaken,
                    multiple: true,
                    selected: _ids.contains(choice.table.id),
                    onChanged: choice.free ? () => _toggle(choice.table.id) : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: ActionButton(
              label: l10n.doneAction,
              onPressed: seats >= widget.guests ? () => Navigator.of(context).pop(chosen) : null,
            ),
          ),
        ],
      ),
    );
  }
}
