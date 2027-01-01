import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_choice.dart';
import '../../data/table_pick.dart';
import 'dining_table_tiles.dart';
import 'table_choice_tile.dart';

class TableChoiceSheet extends StatefulWidget {
  const TableChoiceSheet({
    super.key,
    required this.choices,
    required this.current,
    required this.guests,
    required this.guestIsTold,
  });

  static const maxWordLength = 200;
  static const _listShare = 0.45;
  static const _tileWidth = 92.0;
  static const _tileHeight = 64.0;

  final List<TableChoice> choices;
  final List<BookingTable> current;
  final int guests;
  final bool guestIsTold;

  static Future<TablePick?> show(
    BuildContext context, {
    required List<TableChoice> choices,
    required List<BookingTable> current,
    required int guests,
    bool guestIsTold = false,
  }) => showAmansiModalSheet<TablePick>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => TableChoiceSheet(choices: choices, current: current, guests: guests, guestIsTold: guestIsTold),
  );

  @override
  State<TableChoiceSheet> createState() => _TableChoiceSheetState();
}

class _TableChoiceSheetState extends State<TableChoiceSheet> {
  final _word = TextEditingController();
  late final _currentIds = {for (final table in widget.current) table.id};
  late final _ids = {
    for (final choice in widget.choices)
      if (choice.free && _currentIds.contains(choice.table.id)) choice.table.id,
  };

  List<BookingTable> get _chosen => [
    for (final choice in widget.choices)
      if (_ids.contains(choice.table.id)) choice.table,
  ];

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  void _pick(BookingTable table) => setState(() {
    if (_ids.remove(table.id)) return;
    if (table.seats >= widget.guests) _ids.clear();
    _ids.add(table.id);
  });

  void _confirm() {
    final word = _word.text.trim();
    Navigator.of(context).pop(TablePick(tables: _chosen, word: word.isEmpty ? null : word));
  }

  List<Widget> _areas(AppLocalizations l10n) {
    final areas = {for (final choice in widget.choices) choice.table.area};
    return [
      for (final area in areas) ...[
        if (areas.length > 1 || area != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
            child: Text(area ?? l10n.otherTables, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        DiningTableTiles(
          tileWidth: TableChoiceSheet._tileWidth,
          tileHeight: TableChoiceSheet._tileHeight,
          children: [
            for (final choice in widget.choices.where((choice) => choice.table.area == area))
              TableChoiceTile(
                key: ValueKey(choice.table.id),
                choice: choice,
                current: _currentIds.contains(choice.table.id),
                selected: _ids.contains(choice.table.id),
                onTap: () => _pick(choice.table),
              ),
          ],
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = BookingStrings.of(context);
    final chosen = _chosen;
    final fits = chosen.seats >= widget.guests;
    final changed = _ids.length != _currentIds.length || !_ids.containsAll(_currentIds);
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.guestIsTold ? l10n.changeTableTitle : l10n.chooseTablesTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.chosenPlaces(chosen.seats, strings.guests(widget.guests)),
            style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
          ),
          const SizedBox(height: AmansiSpacing.s),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * TableChoiceSheet._listShare),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _areas(l10n)),
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          if (widget.guestIsTold) ...[
            AmansiNote(icon: AmansiIcons.notifications, message: l10n.guestToldOfChange),
            const SizedBox(height: AmansiSpacing.s),
            AmansiTextField(
              controller: _word,
              hintText: l10n.wordForGuestHint,
              dense: true,
              maxLength: TableChoiceSheet.maxWordLength,
            ),
            const SizedBox(height: AmansiSpacing.m),
          ],
          ActionButton(
            label: chosen.isEmpty ? l10n.chooseTablesTitle : l10n.seatAt(strings.atTables(chosen.numbers)),
            onPressed: fits && (changed || !widget.guestIsTold) ? _confirm : null,
          ),
        ],
      ),
    );
  }
}
