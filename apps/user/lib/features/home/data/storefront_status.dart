import 'package:intl/intl.dart';
import '../../../l10n/generated/app_localizations.dart';

String describeAvailability(
  AppLocalizations l10n, {
  required String availability,
  required DateTime? nextOpensAt,
}) {
  if (availability == 'OPEN') return l10n.openStatusLabel;
  if (nextOpensAt != null) {
    return l10n.closedOpensAtLabel(DateFormat.Hm().format(nextOpensAt));
  }
  return l10n.closedStatusLabel;
}

String? describeCannotOrderReason(AppLocalizations l10n, String? reasonCode, {String? minimumOrder}) {
  switch (reasonCode) {
    case 'BUSINESS_NOT_ACTIVE':
      return l10n.reasonBusinessNotActiveMessage;
    case 'LOCATION_CLOSED':
      return l10n.reasonLocationClosedMessage;
    case 'LOCATION_TEMPORARILY_UNAVAILABLE':
      return l10n.reasonLocationTemporarilyUnavailableMessage;
    case 'OUTSIDE_OPENING_HOURS':
      return l10n.reasonOutsideOpeningHoursMessage;
    case 'OUTSIDE_DELIVERY_AREA':
      return l10n.reasonOutsideDeliveryAreaMessage;
    case 'BELOW_MINIMUM_ORDER':
      return minimumOrder == null ? null : l10n.reasonBelowMinimumOrderMessage(minimumOrder);
    default:
      return null;
  }
}
