import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../bookings/data/dining_table.dart';
import '../../../bookings/presentation/table_words.dart';
import '../../../bookings/presentation/widgets/dining_table_tiles.dart';
import '../../data/card_size.dart';
import '../../data/table_card.dart';
import '../widgets/card_size_picker.dart';
import '../widgets/outlined_choice.dart';
import 'cards_preview_screen.dart';

class PrintCardsScreen extends StatefulWidget {
  const PrintCardsScreen({super.key, required this.tables, required this.chosen});

  final List<DiningTable> tables;
  final Set<String> chosen;

  @override
  State<PrintCardsScreen> createState() => _PrintCardsScreenState();
}

class _PrintCardsScreenState extends State<PrintCardsScreen> {
  static const _codeSize = 40.0;

  late final _chosen = {...widget.chosen};
  CardSize _size = CardSize.medium;

  bool get _allChosen => _chosen.length == widget.tables.length;

  void _toggle(String id) => setState(() {
    if (!_chosen.remove(id)) _chosen.add(id);
  });

  void _toggleAll() => setState(() {
    final all = _allChosen;
    _chosen.clear();
    if (!all) _chosen.addAll(widget.tables.map((table) => table.table.id));
  });

  void _preview(AppLocalizations l10n) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CardsPreviewScreen(
        size: _size,
        cards: [
          for (final table in widget.tables)
            if (_chosen.contains(table.table.id)) TableCard(label: table.table.label(l10n), link: table.link),
        ],
      ),
    ),
  );

  Widget _tile(AppLocalizations l10n, DiningTable table) => OutlinedChoice(
    key: ValueKey(table.table.id),
    label: table.table.label(l10n),
    selected: _chosen.contains(table.table.id),
    onTap: () => _toggle(table.table.id),
    child: FittedBox(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AmansiSpacing.xs,
        children: [
          AmansiQrCode(data: table.link, size: _codeSize),
          Text('${table.table.number}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.printCodesTitle),
      bottomNavigationBar: AmansiBottomBar(
        child: ActionButton(
          label: l10n.seePagesAction(_size.pagesFor(_chosen.length)),
          onPressed: _chosen.isEmpty ? null : () => _preview(l10n),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AmansiSectionCard(
            title: l10n.tablesChosen(_chosen.length, widget.tables.length),
            trailing: AmansiTextButton(
              fontSize: 14,
              label: _allChosen ? l10n.chooseNoneAction : l10n.chooseAllAction,
              onPressed: _toggleAll,
            ),
            child: DiningTableTiles(
              tileWidth: 72,
              tileHeight: 84,
              children: [for (final table in widget.tables) _tile(l10n, table)],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(
            title: l10n.cardSizeTitle,
            child: CardSizePicker(size: _size, onChanged: (size) => setState(() => _size = size)),
          ),
        ],
      ),
    );
  }
}
