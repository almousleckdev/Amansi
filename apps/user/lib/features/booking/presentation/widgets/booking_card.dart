import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_status.dart';
import '../../data/booking_dto.dart';
import '../occasion_label.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.now,
    required this.onChange,
    required this.onCancel,
    required this.onDelete,
  });

  final BookingDto booking;
  final DateTime now;
  final VoidCallback onChange;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  static const _visibleDishImages = 3;

  bool get _canChange => booking.status.isOpen && booking.startsAt.isAfter(now);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final when = operatingTime(booking.startsAt);
    final reason = booking.reason;
    final dishCount = booking.items.fold<int>(0, (sum, item) => sum + item.quantity);

    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _DateBadge(month: DateFormat.MMM(localeName).format(when).toUpperCase(), day: '${when.day}'),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${toBeginningOfSentenceCase(DateFormat.EEEE(localeName).format(when), localeName)} · '
                      '${formatOperatingTime(booking.startsAt)}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.bookingGuestsCount(booking.partySize)} · ${occasionLabel(l10n, booking.occasion)}',
                      style: const TextStyle(color: AmansiColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              AmansiStatusPill(label: _statusLabel(l10n), tone: _tone),
            ],
          ),
          if (dishCount > 0) ...[
            const SizedBox(height: AmansiSpacing.m),
            Container(
              padding: const EdgeInsets.all(AmansiSpacing.s),
              decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  for (final item in booking.items.take(_visibleDishImages))
                    Padding(
                      padding: const EdgeInsets.only(right: AmansiSpacing.xs),
                      child: AmansiImageTile(url: item.imageUrl, size: 36, placeholder: AmansiIcons.restaurant),
                    ),
                  const SizedBox(width: AmansiSpacing.xs),
                  Expanded(
                    child: Text(
                      '${l10n.bookingDishesCount(dishCount)} · ${booking.estimatedTotal.format(localeName)}',
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (reason != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(l10n.bookingReasonLabel(reason), style: const TextStyle(color: AmansiColors.danger, fontSize: 13)),
          ],
          if (!_canChange) ...[
            const SizedBox(height: AmansiSpacing.s),
            const AmansiDivider(),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AmansiTextButton(label: l10n.bookingDeleteAction, color: AmansiColors.danger, onPressed: onDelete),
            ),
          ],
          if (_canChange) ...[
            const SizedBox(height: AmansiSpacing.m),
            const AmansiDivider(),
            const SizedBox(height: AmansiSpacing.s),
            Row(
              children: [
                Expanded(
                  child: AmansiButton(label: l10n.bookingEditAction, secondary: true, onPressed: onChange),
                ),
                const SizedBox(width: AmansiSpacing.s),
                Expanded(
                  child: AmansiButton(
                    label: l10n.bookingCancelShortAction,
                    secondary: true,
                    foregroundColor: AmansiColors.danger,
                    onPressed: onCancel,
                  ),
                ),
              ],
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

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.month, required this.day});

  final String month;
  final String day;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            month,
            style: const TextStyle(
              color: AmansiColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            day,
            style: const TextStyle(color: AmansiColors.primary, fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
