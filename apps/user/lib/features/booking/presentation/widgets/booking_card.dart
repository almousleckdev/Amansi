import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_dtos.dart';
import '../occasion_label.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, required this.now, required this.onCancel});

  final BookingDto booking;
  final DateTime now;
  final VoidCallback onCancel;

  bool get _canCancel => booking.status.isOpen && booking.startsAt.isAfter(now);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final when = operatingTime(booking.startsAt);
    final reason = booking.reason;

    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${DateFormat.MMMEd(localeName).format(when)} · ${formatOperatingTime(booking.startsAt)}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              AmansiStatusPill(label: _statusLabel(l10n), tone: _tone),
            ],
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            '${l10n.bookingGuestsCount(booking.partySize)} · ${occasionLabel(l10n, booking.occasion)}',
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
          if (reason != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(l10n.bookingReasonLabel(reason), style: const TextStyle(color: AmansiColors.danger, fontSize: 13)),
          ],
          if (_canCancel) ...[
            const SizedBox(height: AmansiSpacing.s),
            AmansiButton(
              label: l10n.bookingCancelAction,
              secondary: true,
              foregroundColor: AmansiColors.danger,
              onPressed: onCancel,
            ),
          ],
        ],
      ),
    );
  }

  AmansiStatusTone get _tone => switch (booking.status) {
        BookingStatus.accepted => AmansiStatusTone.positive,
        BookingStatus.declined || BookingStatus.cancelled => AmansiStatusTone.negative,
        BookingStatus.pending => AmansiStatusTone.neutral,
      };

  String _statusLabel(AppLocalizations l10n) => switch (booking.status) {
        BookingStatus.pending => l10n.bookingStatusPending,
        BookingStatus.accepted => l10n.bookingStatusAccepted,
        BookingStatus.declined => l10n.bookingStatusDeclined,
        BookingStatus.cancelled => l10n.bookingStatusCancelled,
      };
}
