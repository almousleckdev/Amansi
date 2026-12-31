import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_kind.dart';

extension OfferKindWords on OfferKind {
  String tab(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion => l10n.offersTab,
    OfferKind.coupon => l10n.couponsTab,
    OfferKind.campaign => l10n.campaignsTab,
  };

  String title(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion => l10n.offerTitle,
    OfferKind.coupon => l10n.couponTitle,
    OfferKind.campaign => l10n.campaignTitle,
  };

  String createAction(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion => l10n.newOfferAction,
    OfferKind.coupon => l10n.newCouponAction,
    OfferKind.campaign => l10n.newCampaignAction,
  };

  String emptyTitle(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion => l10n.noOffersTitle,
    OfferKind.coupon => l10n.noCouponsTitle,
    OfferKind.campaign => l10n.noCampaignsTitle,
  };

  String emptyMessage(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion => l10n.noOffersMessage,
    OfferKind.coupon => l10n.noCouponsMessage,
    OfferKind.campaign => l10n.noCampaignsMessage,
  };

  String createdMessage(AppLocalizations l10n) => switch (this) {
    OfferKind.promotion || OfferKind.coupon => l10n.offerDraftSavedMessage,
    OfferKind.campaign => l10n.campaignCreatedMessage,
  };
}
