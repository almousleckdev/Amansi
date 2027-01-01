import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../table_service/presentation/table_error_message.dart';
import '../../../table_service/presentation/widgets/table_ordering_card.dart';
import '../../../table_cards/data/card_size.dart';
import '../../../table_cards/presentation/cards_document_for.dart';
import '../../../table_cards/presentation/save_cards.dart';
import '../../../table_cards/presentation/screens/print_cards_screen.dart';
import '../../../table_cards/presentation/table_card_of.dart';
import '../../../table_cards/presentation/widgets/table_action.dart';
import '../../../table_cards/presentation/widgets/table_sheet.dart';
import '../../data/booking_setup.dart';
import '../../data/dining_table.dart';
import '../providers/booking_setup_provider.dart';
import '../widgets/booking_setup_loader.dart';
import '../widgets/dining_tables_card.dart';
import 'add_tables_screen.dart';
import 'dining_table_screen.dart';
import 'first_tables_screen.dart';

class DiningTablesScreen extends ConsumerStatefulWidget {
  const DiningTablesScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<DiningTablesScreen> createState() => _DiningTablesScreenState();
}

class _DiningTablesScreenState extends ConsumerState<DiningTablesScreen> with ApiActionRunner {
  Future<T?> _open<T>(Widget screen) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

  Future<bool> _send(Future<void> Function() change) async {
    final done = await run(change, describe: tableErrorMessage);
    if (mounted) ref.invalidate(bookingSetupProvider(widget.locationId));
    return done && mounted;
  }

  Future<void> _use(DiningTable table, {required bool inUse}) =>
      _send(() => ref.read(bookingSetupRepositoryProvider).useTable(widget.locationId, table.table.id, inUse: inUse));

  Future<void> _add(BookingSetup setup) async {
    final added = await _open<List<DiningTable>>(AddTablesScreen(locationId: widget.locationId, setup: setup));
    if (added == null || !mounted) return;
    final latest = await ref.read(bookingSetupProvider(widget.locationId).future);
    if (mounted) await _print(latest.inUse, {for (final table in added) table.table.id});
  }

  Future<void> _print(List<DiningTable> tables, Set<String> chosen) =>
      _open<void>(PrintCardsScreen(tables: tables, chosen: chosen));

  Future<void> _saveCard(DiningTable table) {
    final card = tableCardOf(table, AppLocalizations.of(context));
    final document = cardsDocumentFor(ref, cards: [card], size: CardSize.large);
    return saveCards(context, ref, document: document, name: card.label, pages: 1);
  }

  Future<void> _openTable(DiningTable table) async {
    final action = await TableSheet.show(context, table);
    if (action == null || !mounted) return;
    await switch (action) {
      TableAction.save => _saveCard(table),
      TableAction.print => _print([table], {table.table.id}),
      TableAction.edit => _open<void>(DiningTableScreen(locationId: widget.locationId, saved: table)),
      TableAction.replace => _replaceCode(table),
      TableAction.use => _use(table, inUse: true),
      TableAction.stop => _use(table, inUse: false),
    };
  }

  Future<void> _replaceCode(DiningTable table) async {
    final l10n = AppLocalizations.of(context);
    final number = table.table.number;
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.replaceCodeTitle(number),
      content: l10n.replaceCodeMessage,
      confirmText: l10n.replaceCodeConfirm,
      cancelText: l10n.cancelAction,
    );
    if (!sure || !mounted) return;
    final replaced = await _send(
      () => ref.read(bookingSetupRepositoryProvider).replaceCode(widget.locationId, table.table.id),
    );
    if (replaced && mounted) {
      showAmansiMessage(context, l10n.codeReplaced(number), tone: AmansiMessageTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setup = ref.watch(bookingSetupProvider(widget.locationId)).valueOrNull;
    if (setup != null && setup.tables.isEmpty) return FirstTablesScreen(locationId: widget.locationId);
    final inUse = setup?.inUse ?? const <DiningTable>[];
    return BookingSetupLoader(
      title: l10n.tablesAndCodesTitle,
      locationId: widget.locationId,
      saving: busy,
      bottomBar: inUse.isEmpty
          ? null
          : AmansiBottomBar(
              child: ActionButton(
                label: l10n.printCodesTitle,
                onPressed: () => _print(inUse, {for (final table in inUse) table.table.id}),
              ),
            ),
      builder: (setup) => [
        TableOrderingCard(locationId: widget.locationId),
        const SizedBox(height: AmansiSpacing.m),
        ActionButton.secondary(label: l10n.addTablesTitle, onPressed: () => _add(setup)),
        const SizedBox(height: AmansiSpacing.m),
        MutedNote(l10n.tapTableHint),
        for (final MapEntry(key: area, value: tables) in setup.inUseByArea.entries)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.m),
            child: DiningTablesCard(
              title: area ?? l10n.myTablesTitle,
              subtitle: l10n.tablesSummary(tables.length, tables.fold(0, (seats, table) => seats + table.table.seats)),
              tables: tables,
              onOpen: _openTable,
            ),
          ),
        if (setup.unused.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.m),
            child: DiningTablesCard(
              title: l10n.unusedTablesTitle,
              subtitle: l10n.unusedTablesHint,
              tables: setup.unused,
              onOpen: _openTable,
            ),
          ),
      ],
    );
  }
}
