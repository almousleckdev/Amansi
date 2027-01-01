import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/chip_choice.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_setup.dart';
import '../../data/dining_table.dart';
import '../../data/table_range.dart';
import '../providers/booking_setup_provider.dart';
import '../table_range_draft.dart';
import '../widgets/number_tiles.dart';
import '../widgets/table_numbers_card.dart';

class AddTablesScreen extends ConsumerStatefulWidget {
  const AddTablesScreen({super.key, required this.locationId, required this.setup});

  final String locationId;
  final BookingSetup setup;

  @override
  ConsumerState<AddTablesScreen> createState() => _AddTablesScreenState();
}

class _AddTablesScreenState extends ConsumerState<AddTablesScreen> with ApiActionRunner {
  late final _draft = TableRangeDraft(widget.setup);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    List<DiningTable> added = const [];
    final done = await run(() async {
      added = await ref.read(bookingSetupRepositoryProvider).addTables(widget.locationId, _draft.range);
    });
    if (!mounted) return;
    ref.invalidate(bookingSetupProvider(widget.locationId));
    if (!done) return;
    showAmansiMessage(
      context,
      AppLocalizations.of(context).tablesCreated(added.length),
      tone: AmansiMessageTone.success,
    );
    Navigator.of(context).pop(added);
  }

  Widget _seats(AppLocalizations l10n) => AmansiSectionCard(
    title: l10n.seatsPerTableTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AmansiSpacing.s,
      children: [
        ChipChoice<int?>(
          choices: const [...TableRangeDraft.usualSeats, null],
          describe: (seats) => seats == null ? l10n.typeOther : '$seats',
          isSelected: (seats) => seats == null ? _draft.choosesSeats : !_draft.choosesSeats && seats == _draft.seats,
          onSelected: (seats) => seats == null ? _draft.chooseOtherSeats() : _draft.chooseSeats(seats),
          backgroundColor: AmansiColors.surfaceMuted,
        ),
        if (_draft.choosesSeats)
          SeatStepperRow(
            label: l10n.tableSeatsLabel,
            count: _draft.seats,
            least: 1,
            most: DiningTable.mostSeats,
            onChanged: _draft.changeSeats,
          ),
        MutedNote(l10n.changeTableLaterNote),
      ],
    ),
  );

  Widget _area(AppLocalizations l10n) => AmansiSectionCard(
    title: l10n.tablesAreaTitle,
    trailing: MutedNote(l10n.documentOptional),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AmansiSpacing.s,
      children: [
        ChipChoice<String?>(
          choices: [l10n.areaRoom, l10n.areaTerrace, null],
          describe: (area) => area ?? l10n.typeOther,
          isSelected: (area) => area == null ? _draft.writesArea : area == _draft.area,
          onSelected: (area) => area == null ? _draft.writeArea() : _draft.chooseArea(area),
          backgroundColor: AmansiColors.surfaceMuted,
        ),
        if (_draft.writesArea)
          ApplicationTextField(
            controller: _draft.otherArea,
            hint: l10n.tableAreaHint,
            color: AmansiColors.surfaceMuted,
            inputFormatters: [LengthLimitingTextInputFormatter(DiningTable.longestArea)],
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => SaveScaffold(
        title: l10n.addTablesTitle,
        draft: _draft,
        saving: busy,
        onSave: _create,
        saveLabel: l10n.createTablesAction(_draft.newNumbers.length),
        builder: (_) => [
          TableNumbersCard(draft: _draft, most: TableRange.most, highest: DiningTable.highestNumber),
          const SizedBox(height: AmansiSpacing.m),
          _seats(l10n),
          const SizedBox(height: AmansiSpacing.m),
          _area(l10n),
          if (_draft.newNumbers.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.m),
            AmansiSectionCard(
              title: l10n.oneCodePerTableTitle,
              child: NumberTiles(numbers: _draft.newNumbers),
            ),
          ],
        ],
      ),
    );
  }
}
