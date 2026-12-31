import 'dart:async';

import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../guest_booking_draft.dart';
import '../providers/agenda_day_provider.dart';
import '../providers/free_tables_provider.dart';
import '../providers/free_times_provider.dart';
import '../providers/operating_today_provider.dart';
import '../refresh_bookings.dart';
import '../widgets/free_tables_card.dart';
import '../widgets/free_times_card.dart';
import '../widgets/seat_stepper_row.dart';

class AddBookingScreen extends ConsumerStatefulWidget {
  const AddBookingScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<AddBookingScreen> createState() => _AddBookingScreenState();
}

class _AddBookingScreenState extends ConsumerState<AddBookingScreen> with ApiActionRunner {
  static const _daysAhead = 60;

  late final _draft = GuestBookingDraft(day: ref.read(agendaDayProvider));
  late final _requestId = ref.read(requestIdGeneratorProvider).next();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final today = ref.read(operatingTodayProvider);
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: DateTime(_draft.day.year, _draft.day.month, _draft.day.day),
      firstDate: first,
      lastDate: DateTime(first.year, first.month, first.day + _daysAhead),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (picked != null) _draft.changeDay(DateTime.utc(picked.year, picked.month, picked.day));
  }

  Future<void> _add() async {
    final booking = _draft.booking(requestId: _requestId, locationId: widget.locationId);
    final added = await run(() => ref.read(bookingRepositoryProvider).add(booking));
    if (!mounted) return;
    if (!added) {
      ref
        ..invalidate(freeTimesProvider)
        ..invalidate(freeTablesProvider);
      unawaited(refreshBookings(ref));
      return;
    }
    ref.read(agendaDayProvider.notifier).state = _draft.day;
    unawaited(refreshBookings(ref));
    showAmansiMessage(context, AppLocalizations.of(context).bookingAddedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop(true);
  }

  List<Widget> _client(AppLocalizations l10n) => [
    MutedNote(l10n.addedBookingHint),
    const SizedBox(height: AmansiSpacing.m),
    ApplicationLabel(
      label: l10n.guestNameLabel,
      child: ApplicationTextField(
        controller: _draft.name,
        hint: l10n.guestNameHint,
        inputFormatters: [LengthLimitingTextInputFormatter(GuestBookingDraft.longestName)],
      ),
    ),
    const SizedBox(height: AmansiSpacing.m),
    ApplicationLabel(
      label: l10n.guestPhoneLabel,
      child: PhoneNumberField(
        controller: _draft.phone,
        placeholder: l10n.memberPhoneHint,
        errorText: _draft.phoneIsWrong ? l10n.businessPhoneInvalid : null,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AmansiSpacing.m);
    return SaveScaffold(
      title: l10n.addBookingAction,
      draft: _draft,
      saving: busy,
      onSave: _add,
      builder: (_) => [
        ..._client(l10n),
        gap,
        AmansiSectionCard(
          child: Column(
            children: [
              AmansiDetailRow(
                icon: AmansiIcons.calendar,
                label: l10n.bookingDayLabel,
                value: toBeginningOfSentenceCase(DateFormat.yMMMMEEEEd(l10n.localeName).format(_draft.day)),
                trailing: const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
                onTap: _pickDay,
              ),
              const AmansiDivider(),
              SeatStepperRow(
                icon: AmansiIcons.guests,
                label: BookingStrings.of(context).guests(_draft.guests),
                count: _draft.guests,
                least: 1,
                most: GuestBookingDraft.mostGuests,
                onChanged: _draft.changeGuests,
              ),
            ],
          ),
        ),
        gap,
        FreeTimesCard(locationId: widget.locationId, draft: _draft),
        gap,
        if (_draft.startsAt case final startsAt?)
          FreeTablesCard(locationId: widget.locationId, draft: _draft, startsAt: startsAt),
      ],
    );
  }
}
