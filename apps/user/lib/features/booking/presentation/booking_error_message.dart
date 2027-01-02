import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import '../../../core/network/api_error_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';

String describeBookingError(BuildContext context, ApiException error) {
  final l10n = AppLocalizations.of(context);
  switch (error.code) {
    case 'BOOKING_SLOT_FULL':
      return l10n.bookingErrorSlotFull;
    case 'BOOKING_CLOSED':
      return l10n.bookingErrorClosed;
    case 'BOOKING_TOO_SOON':
      return l10n.bookingErrorTooSoon;
    case 'BOOKING_TOO_FAR':
      return l10n.bookingErrorTooFar;
    case 'BOOKING_PARTY_SIZE':
      return l10n.bookingErrorPartySize;
    case 'BOOKING_NOT_ACCEPTING':
      return l10n.bookingErrorNotAccepting;
    case 'BOOKING_UNKNOWN_DISH':
      return l10n.bookingErrorUnknownDish;
    case 'BOOKING_INVALID_OPTIONS':
      return l10n.bookingErrorInvalidOptions;
    case 'BOOKING_ALREADY_BOOKED':
      return l10n.bookingErrorAlreadyBooked;
    case 'BOOKING_TABLE_IS_FREE':
      return l10n.watchTableIsFree;
    case 'BOOKING_TOO_MANY_WATCHES':
      return l10n.watchTableTooMany;
    case 'BOOKING_UNKNOWN_EXTRA':
      return l10n.extraNotOffered;
    case 'BOOKING_EXTRA_TOO_LATE':
      return l10n.extraTooLate;
    case 'BOOKING_TABLE_TAKEN':
      return l10n.bookingErrorTableTaken;
    case 'BOOKING_TOO_MANY_PARTIES':
      return l10n.partyTooMany;
    case 'BOOKING_IS_A_PARTY':
      return l10n.partyIsWithRestaurant;
    case 'PARTY_PROPOSAL_CHANGED':
      return l10n.partyProposalChanged;
    case 'PARTY_NO_LONGER_OPEN':
      return l10n.partyNoLongerOpen;
    case 'BOOKING_PASSED':
      return l10n.bookingErrorPassed;
    default:
      return localizeApiError(context, error);
  }
}
