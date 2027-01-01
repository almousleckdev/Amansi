import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/booking_readiness.dart';
import '../booking_words.dart';

class AcceptBookingsCard extends StatelessWidget {
  const AcceptBookingsCard({super.key, required this.accepts, required this.readiness, required this.onChanged});

  final bool accepts;
  final BookingReadiness readiness;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.acceptBookingsLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                MutedNote(readiness.reason(l10n)),
              ],
            ),
          ),
          Semantics(
            label: l10n.acceptBookingsLabel,
            child: AmansiSwitch(value: accepts, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}
