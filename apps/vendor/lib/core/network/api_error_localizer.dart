import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

String localizeApiError(
  BuildContext context,
  ApiException failure, {
  String? invalidCredentialsMessage,
  String? refusedMessage,
}) {
  final l10n = AppLocalizations.of(context);
  return switch (failure) {
    ApiException(kind: ApiErrorKind.passwordNotSet) => l10n.passwordNotSetMessage,
    ApiException(kind: ApiErrorKind.accountRemoved) => l10n.accountClosedMessage,
    ApiException(code: 'ACCOUNT_LOCKED') => l10n.accountClosedMessage,
    ApiException(code: 'PASSWORD_CONFIRMATION_FAILED') => SignInStrings.of(context).currentPasswordIncorrect,
    ApiException(code: 'ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS') => l10n.closeRestaurantBlockedByOrders,
    ApiException(code: 'ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS') => l10n.closeRestaurantBlockedByBookings,
    ApiException(code: 'ACCOUNT_ALREADY_REGISTERED') => l10n.accountAlreadyRegisteredMessage,
    ApiException(code: 'BOOKING_SLOT_FULL') => l10n.bookingSlotFullMessage,
    ApiException(code: 'BOOKING_CLOSED') => l10n.bookingClosedMessage,
    ApiException(code: 'PARTY_NO_LONGER_OPEN') => l10n.partyNoLongerOpenMessage,
    ApiException(code: 'BOOKING_IS_A_PARTY') => l10n.partyIsNotEditableMessage,
    ApiException(code: 'BOOKING_PASSED') => l10n.bookingPassedMessage,
    ApiException(code: 'BOOKING_TOO_EARLY') => l10n.attendanceTooEarlyMessage,
    ApiException(code: 'BOOKING_DAY_OVER') => l10n.attendanceDayOverMessage,
    ApiException(code: 'BOOKING_TABLE_TAKEN') => l10n.tableTakenMessage,
    ApiException(code: 'BOOKING_TABLES_TOO_SMALL') => l10n.tablesTooSmallMessage,
    ApiException(code: 'BOOKING_UNKNOWN_TABLE') => l10n.unknownTableMessage,
    ApiException(code: 'REQUEST_ALREADY_USED') => l10n.bookingAlreadyAddedMessage,
    ApiException(code: 'TABLE_NUMBER_TAKEN') => l10n.tableNumberTakenMessage,
    ApiException(code: 'TABLE_NUMBERS_TAKEN') => l10n.tableNumbersTakenMessage,
    ApiException(code: 'TABLES_ALREADY_STARTED') => l10n.tablesAlreadyStartedMessage,
    ApiException(code: 'TABLE_HAS_BOOKINGS') => l10n.tableHasBookingsMessage,
    ApiException(code: 'REVIEW_HIDDEN') => l10n.reviewHiddenMessage,
    ApiException(code: 'ALREADY_REPORTED') => l10n.reviewAlreadyReportedMessage,
    ApiException(code: 'COUPON_CODE_TAKEN') => l10n.couponCodeTakenMessage,
    ApiException(code: 'OFFER_PAUSED_BY_PLATFORM') => l10n.offerPausedByNaddinaError,
    ApiException(code: 'SET_MENU_DISH_MISSING') => l10n.setMenuDishMissingMessage,
    ApiException(code: 'SET_MENU_NOT_CHEAPER') => l10n.setMenuNotCheaperMessage,
    ApiException(code: 'DISCOUNT_TOO_HIGH') => l10n.discountTooHighMessage,
    ApiException(code: 'PROMOTION_WITHOUT_DISH') => l10n.promotionWithoutDishMessage,
    ApiException(code: 'DISH_IS_A_GIFT') => l10n.dishIsAGiftMessage,
    ApiException(code: 'GIFT_DISH_NOT_ON_SALE') => l10n.giftDishNotOnSaleMessage,
    ApiException(code: 'GIFT_DISH_CHEAPER') => l10n.giftDishCheaperMessage,
    ApiException(code: 'GIFT_NO_LONGER_AVAILABLE') => l10n.giftGoneMessage,
    ApiException(code: 'DISH_PRICE_RAISED_RECENTLY') => l10n.priceRaisedRecentlyMessage,
    ApiException(code: 'DISH_IN_PROMOTION') => l10n.dishInPromotionMessage,
    ApiException(code: 'OFFER_STATE_INVALID' || 'CAMPAIGN_STATE_INVALID') => l10n.offerStateChangedMessage,
    ApiException(kind: ApiErrorKind.domainRuleViolated) when refusedMessage != null => refusedMessage,
    _ => ApiErrorStrings.of(context).describe(failure, invalidCredentialsMessage: invalidCredentialsMessage),
  };
}
