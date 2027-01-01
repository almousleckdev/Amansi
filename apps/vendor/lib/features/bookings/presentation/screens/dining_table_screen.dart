import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dining_table.dart';
import '../dining_table_draft.dart';
import '../providers/booking_setup_provider.dart';
import '../table_words.dart';

class DiningTableScreen extends ConsumerStatefulWidget {
  const DiningTableScreen({super.key, required this.locationId, this.saved, this.suggestedNumber});

  final String locationId;
  final DiningTable? saved;
  final int? suggestedNumber;

  @override
  ConsumerState<DiningTableScreen> createState() => _DiningTableScreenState();
}

class _DiningTableScreenState extends ConsumerState<DiningTableScreen> with ApiActionRunner {
  late final _draft = DiningTableDraft(widget.saved?.table, suggestedNumber: widget.suggestedNumber);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _finish(Future<void> Function() send) async {
    final done = await run(send);
    if (!mounted) return;
    ref.invalidate(bookingSetupProvider(widget.locationId));
    if (!done) return;
    showAmansiMessage(context, AppLocalizations.of(context).tableSaved, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  Future<void> _save() {
    final repository = ref.read(bookingSetupRepositoryProvider);
    final saved = widget.saved;
    return _finish(
      () => saved == null
          ? repository.addTable(widget.locationId, _draft.details)
          : repository.changeTable(widget.locationId, saved.table.id, _draft.details),
    );
  }

  Future<void> _use(DiningTable saved) => _finish(
    () => ref.read(bookingSetupRepositoryProvider).useTable(widget.locationId, saved.table.id, inUse: !saved.active),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = widget.saved;
    return SaveScaffold(
      title: saved == null ? l10n.newTableTitle : saved.table.label(l10n),
      draft: _draft,
      saving: busy,
      onSave: _save,
      builder: (_) => [
        ApplicationLabel(
          label: l10n.tableNumberLabel,
          child: ApplicationTextField(
            controller: _draft.number,
            hint: '${widget.suggestedNumber ?? ''}',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            error: _draft.number.text.isEmpty || _draft.isComplete
                ? null
                : l10n.tableNumberLimits(DiningTable.highestNumber),
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiSectionCard(
          child: SeatStepperRow(
            label: l10n.tableSeatsLabel,
            count: _draft.seats,
            least: 1,
            most: DiningTable.mostSeats,
            onChanged: _draft.changeSeats,
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        ApplicationLabel(
          label: l10n.tableAreaLabel,
          child: ApplicationTextField(
            controller: _draft.area,
            hint: l10n.tableAreaHint,
            inputFormatters: [LengthLimitingTextInputFormatter(DiningTable.longestArea)],
          ),
        ),
        if (saved != null) ...[
          const SizedBox(height: AmansiSpacing.m),
          AmansiTextButton(
            fontSize: 14,
            label: saved.active ? l10n.stopUsingTableAction : l10n.useTableAgainAction,
            onPressed: () => _use(saved),
          ),
          if (saved.active) MutedNote(l10n.stopUsingTableHint),
        ],
      ],
    );
  }
}
