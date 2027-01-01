import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import '../providers/booking_providers.dart';

class BookingMomentPicker extends ConsumerStatefulWidget {
  const BookingMomentPicker({
    super.key,
    required this.locationId,
    required this.draft,
    required this.onChanged,
    this.onSlotChosen,
    this.excludingBookingId,
    this.footer,
  });

  final String locationId;
  final BookingDraft draft;
  final VoidCallback onChanged;
  final VoidCallback? onSlotChosen;
  final String? excludingBookingId;
  final Widget? footer;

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

  Widget _question(String text) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.m, bottom: AmansiSpacing.s),
    child: Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
    ),
  );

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
            most: BookingDraft.maxPartySize,
            onChanged: (guests) => _edit(() => _draft.changePartySize(guests)),
          ),
          _question(l10n.bookingWhichDay),
          BookingDayStrip(today: _today, selected: _day, onSelected: (day) => _edit(() => _draft.changeDate(day))),
          _question(l10n.bookingWhichHour),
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
                : BookingTimeSlotGrid(slots: offered, selectedStart: _draft.slot?.startsAt, onChoose: _chooseSlot),
          ),
          ?widget.footer,
        ],
      ),
    );
  }
}
