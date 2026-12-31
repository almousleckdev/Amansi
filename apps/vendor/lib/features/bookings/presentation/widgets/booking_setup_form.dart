import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_setup.dart';
import '../../data/first_tables.dart';
import '../booking_setup_draft.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/operating_today_provider.dart';
import 'accept_bookings_card.dart';
import 'booking_rules_card.dart';
import 'closed_days_card.dart';
import 'dining_tables_card.dart';
import 'first_tables_card.dart';

class BookingSetupForm extends ConsumerStatefulWidget {
  const BookingSetupForm({super.key, required this.locationId, required this.setup});

  final String locationId;
  final BookingSetup setup;

  @override
  ConsumerState<BookingSetupForm> createState() => _BookingSetupFormState();
}

class _BookingSetupFormState extends ConsumerState<BookingSetupForm> with ApiActionRunner {
  late final _draft = BookingSetupDraft(widget.setup.settings);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final repository = ref.read(bookingSetupRepositoryProvider);
    if (_draft.firstTables.count > 0) {
      await repository.start(widget.locationId, _draft.firstTables);
      if (mounted) _draft.changeFirstTables(const FirstTables());
    }
    if (_draft.settingsChanged) await repository.saveSettings(widget.locationId, _draft.settings);
  }

  Future<void> _save() async {
    final saved = await run(_send);
    if (!mounted) return;
    ref.invalidate(bookingSetupProvider(widget.locationId));
    if (!saved) return;
    showAmansiMessage(context, AppLocalizations.of(context).bookingSetupSaved, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SaveScaffold(
      title: l10n.tablesAndRulesTitle,
      draft: _draft,
      saving: busy,
      onSave: _save,
      builder: (_) {
        final settings = _draft.settings;
        return [
          AcceptBookingsCard(
            accepts: settings.acceptsBookings,
            onChanged: (accepts) => _draft.changeSettings(settings.copyWith(acceptsBookings: accepts)),
          ),
          const SizedBox(height: AmansiSpacing.m),
          if (widget.setup.tables.isEmpty)
            FirstTablesCard(tables: _draft.firstTables, onChanged: _draft.changeFirstTables)
          else
            DiningTablesCard(locationId: widget.locationId, setup: widget.setup),
          const SizedBox(height: AmansiSpacing.m),
          BookingRulesCard(settings: settings, onChanged: _draft.changeSettings),
          const SizedBox(height: AmansiSpacing.m),
          ClosedDaysCard(
            days: settings.closedDays,
            today: ref.watch(operatingTodayProvider),
            onChanged: (days) => _draft.changeSettings(settings.copyWith(closedDays: days)),
          ),
        ];
      },
    );
  }
}
