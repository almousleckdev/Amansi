import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../table_cards/presentation/screens/print_cards_screen.dart';
import '../../../table_cards/presentation/widgets/table_code_choice.dart';
import '../../../table_cards/presentation/widgets/table_code_sheet.dart';
import '../../data/booking_setup.dart';
import '../../data/dining_table.dart';
import '../providers/booking_setup_provider.dart';
import '../widgets/booking_setup_loader.dart';
import '../widgets/dining_table_row.dart';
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
    final done = await run(change);
    if (mounted) ref.invalidate(bookingSetupProvider(widget.locationId));
    return done && mounted;
  }

  Future<void> _use(DiningTable table, bool inUse) =>
      _send(() => ref.read(bookingSetupRepositoryProvider).useTable(widget.locationId, table.table.id, inUse: inUse));

  Future<void> _add(BookingSetup setup) async {
    final added = await _open<List<DiningTable>>(AddTablesScreen(locationId: widget.locationId, setup: setup));
    if (added == null || !mounted) return;
    final latest = await ref.read(bookingSetupProvider(widget.locationId).future);
    if (mounted) _print(latest.inUse, {for (final table in added) table.table.id});
  }

  void _print(List<DiningTable> tables, Set<String> chosen) =>
      _open<void>(PrintCardsScreen(tables: tables, chosen: chosen));

  Future<void> _openCode(DiningTable table) async {
    final choice = await TableCodeSheet.show(context, table);
    if (!mounted) return;
    switch (choice) {
      case TableCodeChoice.print:
        _print([table], {table.table.id});
      case TableCodeChoice.replace:
        await _replaceCode(table);
      case null:
    }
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

  Widget _rows(List<DiningTable> tables) => Column(
    children: [
      for (final table in tables)
        DiningTableRow(
          key: ValueKey(table.table.id),
          table: table,
          onOpen: () => _open<void>(DiningTableScreen(locationId: widget.locationId, saved: table)),
          onCode: () => _openCode(table),
          onUse: (inUse) => _use(table, inUse),
        ),
    ],
  );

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
      actions: [
        if (setup != null)
          AmansiIconButton(icon: AmansiIcons.add, tooltip: l10n.addTablesTitle, onPressed: () => _add(setup)),
      ],
      bottomBar: inUse.isEmpty
          ? null
          : AmansiBottomBar(
              child: ActionButton(
                label: l10n.printCodesTitle,
                onPressed: () => _print(inUse, {for (final table in inUse) table.table.id}),
              ),
            ),
      builder: (setup) => [
        AmansiSectionCard(
          title: l10n.myTablesTitle,
          subtitle: l10n.tablesSummary(setup.tablesInUse, setup.seatsInUse),
          child: _rows(setup.inUse),
        ),
        if (setup.unused.isNotEmpty) ...[
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(title: l10n.unusedTablesTitle, subtitle: l10n.unusedTablesHint, child: _rows(setup.unused)),
        ],
        const SizedBox(height: AmansiSpacing.m),
        MutedNote(l10n.lostCodeNote),
      ],
    );
  }
}
