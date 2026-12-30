import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../booking_seats_draft.dart';

class BookingSeatsSection extends StatelessWidget {
  const BookingSeatsSection({super.key, required this.draft});

  final BookingSeatsDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ApplicationLabel(
          label: l10n.bookingSeatsLabel,
          child: ApplicationTextField(
            controller: draft.field,
            hint: '0',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            error: draft.isTooMany ? l10n.bookingSeatsTooMany(BookingSeatsDraft.most) : null,
          ),
        ),
        const SizedBox(height: AmansiSpacing.s),
        Text(l10n.bookingSeatsHint, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
      ],
    );
  }
}
