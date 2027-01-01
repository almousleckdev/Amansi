import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/presentation/providers/customer_profile_provider.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../application/booking_draft.dart';
import '../providers/booking_providers.dart';
import 'booking_actions.dart';
import 'booking_moment_picker.dart';
import 'next_booking_card.dart';

class BookingTab extends ConsumerStatefulWidget {
  const BookingTab({super.key, required this.locationId, required this.menu});

  final String locationId;
  final RestaurantMenuDto menu;

  @override
  ConsumerState<BookingTab> createState() => _BookingTabState();
}

class _BookingTabState extends ConsumerState<BookingTab> {
  BookingDraft _draft = BookingDraft();

  BookingActions get _actions => BookingActions(context, ref, locationId: widget.locationId);

  Future<void> _book() async {
    final sent = await _actions.openForm(widget.menu, draft: _draft);
    if (mounted) setState(() => _draft = sent ? BookingDraft() : _draft);
  }

  Widget _bookButton(AppLocalizations l10n) {
    final slot = _draft.hasAvailableSlot && !_draft.slotNeedsCheck ? _draft.slot : null;
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.m),
      child: AmansiButton(
        label: slot == null
            ? l10n.bookingMissingTime
            : l10n.bookingBookAction(BookingStrings.of(context).moment(slot.startsAt).toLowerCase()),
        pill: true,
        backgroundColor: AmansiColors.accent,
        foregroundColor: slot == null ? null : AmansiColors.textPrimary,
        onPressed: slot == null ? null : _book,
      ),
    );
  }

  List<Widget> _bookings(AppLocalizations l10n, List<BookingDto> bookings) {
    final now = DateTime.now();
    final coming = [
      for (final booking in bookings)
        if (booking.isComingAt(now)) booking,
    ]..sort((one, other) => one.startsAt.compareTo(other.startsAt));
    final others = [...coming.skip(1), ...bookings.where((booking) => !booking.isComingAt(now))];
    return [
      if (coming.firstOrNull case final next?) ...[
        NextBookingCard(booking: next, onMessage: () => _actions.openChat(next), onOpen: () => _actions.open(next)),
        const SizedBox(height: AmansiSpacing.m),
      ],
      _picker(l10n),
      if (others.isNotEmpty) ...[
        const SizedBox(height: AmansiSpacing.l),
        Text(l10n.bookingOthersTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        for (final booking in others)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.s),
            child: AmansiTappable(
              onTap: () => _actions.open(booking),
              child: AmansiSectionCard(child: BookingSummary(booking: booking)),
            ),
          ),
      ],
    ];
  }

  Widget _picker(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BookingMomentPicker(
        locationId: widget.locationId,
        draft: _draft,
        onChanged: () => setState(() {}),
        footer: _bookButton(l10n),
      ),
      const SizedBox(height: AmansiSpacing.s),
      Text(l10n.bookingPromise, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.menu.location.acceptsBookings) {
      return Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Center(
          child: Text(
            BookingStrings.of(context).notTakingBookings,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
        ),
      );
    }
    final bookings = ref.watch(locationBookingsProvider(widget.locationId));
    ref.watch(customerProfileProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: bookings.when(
          skipLoadingOnReload: true,
          loading: () => [const ShimmerCard(), const SizedBox(height: AmansiSpacing.m), _picker(l10n)],
          error: (error, _) => [
            ErrorRetryView(error: error, onRetry: () => ref.invalidate(locationBookingsProvider(widget.locationId))),
            _picker(l10n),
          ],
          data: (found) => _bookings(l10n, found),
        ),
      ),
    );
  }
}
