import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AcceptBookingsCard extends StatelessWidget {
  const AcceptBookingsCard({super.key, required this.accepts, required this.onChanged});

  final bool accepts;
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
                MutedNote(accepts ? l10n.bookingButtonVisible : l10n.bookingButtonHidden),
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
