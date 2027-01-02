import 'package:amansi_bookings/amansi_bookings.dart';

import '../../../l10n/generated/app_localizations.dart';

extension PartyWords on PartyStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PartyStatus.waiting => l10n.partyWaiting,
    PartyStatus.proposed => l10n.partyToConfirm,
    PartyStatus.accepted => l10n.partyAccepted,
    PartyStatus.declined => l10n.partyDeclined,
    PartyStatus.cancelled => l10n.partyCancelled,
    PartyStatus.expired => l10n.partyExpired,
  };
}
