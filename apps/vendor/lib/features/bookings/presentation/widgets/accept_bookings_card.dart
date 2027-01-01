import 'package:flutter/widgets.dart';

import '../../../../core/widgets/switch_card.dart';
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
    return SwitchCard(
      label: l10n.acceptBookingsLabel,
      note: readiness.reason(l10n),
      value: accepts,
      onChanged: onChanged,
    );
  }
}
