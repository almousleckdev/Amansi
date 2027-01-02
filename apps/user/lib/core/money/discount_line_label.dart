import 'discount_line_dto.dart';
import '../../l10n/generated/app_localizations.dart';

String discountLineLabel(AppLocalizations l10n, DiscountLineDto line) {
  if (line.isCoupon) return l10n.checkoutCouponLine(line.label);
  return line.isLoyaltyGift ? l10n.checkoutGiftLine(line.label) : line.label;
}
