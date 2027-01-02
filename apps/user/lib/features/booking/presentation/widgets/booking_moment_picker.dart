import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import '../providers/booking_providers.dart';
import '../providers/party_providers.dart';
import 'larger_group_button.dart';
import 'watch_table_button.dart';

class BookingMomentPicker extends ConsumerStatefulWidget {
  const BookingMomentPicker({
    super.key,
    required this.locationId,
    required this.draft,
    required this.onChanged,
    this.onSlotChosen,
    this.excludingBookingId,
  });

  final String locationId;
  final BookingDraft draft;
  final VoidCallback onChanged;
  final VoidCallback? onSlotChosen;
  final String? excludingBookingId;

  @override
  ConsumerState<BookingMomentPicker> createState() => _BookingMomentPickerState();
}

class _BookingMomentPickerState extends ConsumerState<BookingMomentPicker> {
  BookingDraft get _draft => widget.draft;

  DateTime get _today => operatingDay(DateTime.now());

  DateTime get _day => _draft.date ?? _today;

  SlotsQuery get _query => (
    locationId: widget.locationId,
    day: _day,
    partySize: _draft.partySize,
    excludingBookingId: widget.excludingBookingId,
  );

  void _settleSlotCheck(AsyncValue<List<SlotDto>> slots) {
    if (!_draft.slotNeedsCheck) return;
    slots.whenOrNull(
      data: (offered) => _afterFrame(() => _draft.confirmSlotAgainst(offered)),
      error: (_, _) => _afterFrame(_draft.skipSlotCheck),
    );
  }

  void _afterFrame(VoidCallback change) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _draft.slotNeedsCheck) _edit(change);
    });
  }

  void _edit(VoidCallback change) {
    change();
    widget.onChanged();
  }

  void _chooseSlot(SlotDto slot) {
    _edit(() {
      if (_draft.date == null) _draft.changeDate(_day);
      _draft.chooseSlot(slot);
    });
    widget.onSlotChosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query;
    final slots = ref.watch(bookingSlotsProvider(query));
    _settleSlotCheck(slots);
    return AmansiSectionCard(
      title: l10n.bookingTableTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SeatStepperRow(
            icon: AmansiIcons.guests,
            label: BookingStrings.of(context).guestsLabel,
            count: _draft.partySize,
            least: 1,
            most:
                ref.watch(bookingTermsProvider(widget.locationId)).valueOrNull?.largestParty ??
                BookingDraft.maxPartySize,
            onChanged: (guests) => _edit(() => _draft.changePartySize(guests)),
          ),
          if (widget.excludingBookingId == null) LargerGroupButton(locationId: widget.locationId),
          const AmansiDivider(),
          BookingDayRow(today: _today, selected: _day, onChosen: (day) => _edit(() => _draft.changeDate(day))),
          const AmansiDivider(),
          if (_draft.slotWasDropped) ...[
            AmansiNote(
              icon: AmansiIcons.info,
              color: AmansiColors.danger,
              backgroundColor: AmansiColors.danger.withValues(alpha: 0.08),
              message: l10n.bookingTimeUnavailableForGuests(_draft.partySize),
            ),
            const SizedBox(height: AmansiSpacing.s),
          ],
          slots.when(
            loading: () => const ShimmerLine(width: 220),
            error: (error, _) =>
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(bookingSlotsProvider(query))),
            data: (offered) => offered.isEmpty
                ? Text(l10n.bookingNoSlotsMessage, style: const TextStyle(color: AmansiColors.textMuted))
                : BookingHourRow(slots: offered, selectedStart: _draft.slot?.startsAt, onChosen: _chooseSlot),
          ),
          if (widget.excludingBookingId == null)
            WatchTableButton(
              locationId: widget.locationId,
              day: _day,
              partySize: _draft.partySize,
              slots: slots.valueOrNull ?? const [],
            ),
        ],
      ),
    );
  }
}
