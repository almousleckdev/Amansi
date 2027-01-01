import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/ask_in_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../booking_refusal.dart';
import '../refresh_bookings.dart';

class BookingActions extends ConsumerStatefulWidget {
  const BookingActions({super.key, required this.booking, this.tables = const [], this.onDark = false, this.onDone});

  final BookingDto booking;
  final List<BookingTable> tables;
  final bool onDark;
  final VoidCallback? onDone;

  @override
  ConsumerState<BookingActions> createState() => _BookingActionsState();
}

class _BookingActionsState extends ConsumerState<BookingActions> with ApiActionRunner {
  void _finish(bool done) {
    if (!mounted) return;
    unawaited(refreshBookings(ref));
    if (done) widget.onDone?.call();
  }

  Future<void> _accept() async {
    final tables = [for (final table in widget.tables) table.id];
    final doneMessage = AppLocalizations.of(context).bookingAcceptedMessage;
    final accepted = await run(
      () => ref.read(bookingRepositoryProvider).accept(widget.booking.id, tableIds: tables.isEmpty ? null : tables),
    );
    if (accepted && mounted) showAmansiMessage(context, doneMessage, tone: AmansiMessageTone.success);
    _finish(accepted);
  }

  Future<void> _refuse(BookingRefusal refusal) async {
    final l10n = AppLocalizations.of(context);
    final bookings = ref.read(bookingRepositoryProvider);
    final addedHere = widget.booking.addedByRestaurant;
    final refused = await askInSheet(
      context,
      title: refusal.title(l10n),
      message: addedHere ? l10n.guestNotTold : l10n.customerReadsReason,
      reasons: [l10n.fullyBookedReason, l10n.closedThatDayReason],
      otherReason: l10n.otherReason,
      hintText: addedHere ? l10n.cancellationReasonHint : l10n.messageToCustomer,
      maxLength: BookingRefusal.maxReasonLength,
      submitLabel: refusal.submitLabel(l10n),
      dismissLabel: l10n.keepBookingAction,
      doneMessage: refusal.doneMessage(l10n),
      send: (reason) => refusal.send(bookings, widget.booking.id, reason),
    );
    _finish(refused);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.booking.status == BookingStatus.accepted) {
      return SizedBox(
        width: double.infinity,
        child: ActionButton.secondary(
          label: l10n.cancelBookingAction,
          foregroundColor: AmansiColors.danger,
          onPressed: () => _refuse(BookingRefusal.cancel),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: ActionButton.secondary(
            label: l10n.refuseAction,
            foregroundColor: widget.onDark ? AmansiColors.surface : AmansiColors.textPrimary,
            onPressed: busy ? null : () => _refuse(BookingRefusal.decline),
          ),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          flex: 2,
          child: ActionButton(
            label: widget.tables.isEmpty
                ? l10n.acceptAction
                : l10n.acceptAt(widget.tables.names(BookingStrings.of(context))),
            loading: busy,
            onPressed: _accept,
          ),
        ),
      ],
    );
  }
}
