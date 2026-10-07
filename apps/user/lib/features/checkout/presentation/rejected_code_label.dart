import '../../../l10n/generated/app_localizations.dart';

String describeRejectedCode(AppLocalizations l10n, String reason) => switch (reason) {
      'UNKNOWN_CODE' => l10n.couponUnknown,
      'NOT_ACTIVE' => l10n.couponNotActive,
      'NOT_YET_VALID' => l10n.couponNotYetValid,
      'EXPIRED' => l10n.couponExpired,
      'MIN_ORDER_NOT_MET' => l10n.couponMinimumOrder,
      'USAGE_LIMIT_REACHED' => l10n.couponUsageLimit,
      'NOT_FOR_THIS_RESTAURANT' => l10n.couponWrongRestaurant,
      'CANNOT_COMBINE' => l10n.couponCannotCombine,
      'NO_EFFECT' => l10n.couponNoEffect,
      _ => l10n.couponUnknown,
    };
