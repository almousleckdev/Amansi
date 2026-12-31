import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.now,
    this.onConfirm,
    required this.onChange,
    required this.onCancel,
    required this.onDelete,
  });

  final BookingDto booking;
  final DateTime now;
  final VoidCallback? onConfirm;
  final VoidCallback? onChange;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  bool get _canChange => booking.isOpenAt(now);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingSummary(booking: booking),
          if (booking.confirmedByCustomer && _canChange) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(l10n.bookingComingConfirmed, style: const TextStyle(color: AmansiColors.success, fontSize: 13)),
          ],
          if (onConfirm != null && booking.canBeConfirmedAt(now)) ...[
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(label: l10n.bookingComingAction, onPressed: onConfirm),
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
}
