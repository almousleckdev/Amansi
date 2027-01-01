import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_setup.dart';
import '../../data/dining_table.dart';
import '../../data/dining_table_details.dart';
import '../providers/booking_setup_provider.dart';
import '../widgets/booking_setup_loader.dart';
import '../widgets/dining_table_grid.dart';
import 'dining_table_screen.dart';
import 'first_tables_screen.dart';

class DiningTablesScreen extends ConsumerStatefulWidget {
  const DiningTablesScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<DiningTablesScreen> createState() => _DiningTablesScreenState();
}

class _DiningTablesScreenState extends ConsumerState<DiningTablesScreen> with ApiActionRunner {
  void _open(DiningTableScreen screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _change(DiningTable table) => _open(DiningTableScreen(locationId: widget.locationId, saved: table));

  Future<void> _addLike(int seats, int number) async {
    final added = await run(
      () => ref
          .read(bookingSetupRepositoryProvider)
          .addTable(widget.locationId, DiningTableDetails(number: number, seats: seats)),
    );
    if (!mounted) return;
    ref.invalidate(bookingSetupProvider(widget.locationId));
    if (added) {
      showAmansiMessage(context, AppLocalizations.of(context).tableAdded(number), tone: AmansiMessageTone.success);
    }
  }

  List<Widget> _groups(AppLocalizations l10n, BookingSetup setup) => [
    Text(
      l10n.tablesSummary(setup.tablesInUse, setup.seatsInUse),
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
    for (final MapEntry(key: seats, value: tables) in setup.bySize.entries)
      AmansiSectionCard(
        title: l10n.tablesOf(seats),
        child: DiningTableGrid(
          tables: tables,
          onOpen: _change,
          addLabel: l10n.addTableOf(seats),
          onAdd: () => _addLike(seats, setup.nextNumber),
        ),
      ),
    if (setup.unused.isNotEmpty)
      AmansiSectionCard(
        title: l10n.unusedTablesTitle,
        child: DiningTableGrid(tables: setup.unused, onOpen: _change),
      ),
    MutedNote(l10n.touchTableHint),
    ActionButton.secondary(
      label: l10n.anotherTableSizeAction,
      onPressed: () => _open(DiningTableScreen(locationId: widget.locationId, suggestedNumber: setup.nextNumber)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setup = ref.watch(bookingSetupProvider(widget.locationId)).valueOrNull;
    if (setup != null && setup.tables.isEmpty) return FirstTablesScreen(locationId: widget.locationId);
    return BookingSetupLoader(
      title: l10n.myTablesTitle,
      locationId: widget.locationId,
      saving: busy,
      builder: (setup) => [
        for (final group in _groups(l10n, setup))
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: group,
          ),
      ],
    );
  }
}
