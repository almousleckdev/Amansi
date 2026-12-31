import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/campaign.dart';
import '../../data/discount_offer.dart';
import '../../data/offer.dart';
import '../../data/offer_action.dart';
import '../../data/offer_kind.dart';
import '../../data/offer_status.dart';
import 'discount_words.dart';

extension OfferWords on Offer {
  String summary(AppLocalizations l10n) => switch (this) {
    final DiscountOffer offer => offer.discount.describe(l10n),
    final Campaign campaign => l10n.campaignContent(campaign.promotions, campaign.coupons),
    _ => title,
  };

  String dates(AppLocalizations l10n) {
    final day = DateFormat.yMMMd(l10n.localeName);
    return '${day.format(period.start.toLocal())} – ${day.format(period.end.toLocal())}';
  }

  String actionLabel(OfferAction action, AppLocalizations l10n) => switch (action) {
    OfferAction.submit when record.status == OfferStatus.rejected => l10n.sendAgainAction,
    OfferAction.submit => l10n.publishAction,
    OfferAction.pause => l10n.pauseOfferAction,
    OfferAction.resume => l10n.resumeOfferAction,
    OfferAction.end => l10n.endOfferAction,
  };

  String? pauseHint(AppLocalizations l10n) => kind == OfferKind.campaign ? l10n.pauseCampaignHint : null;

  String doneMessage(OfferStatus status, AppLocalizations l10n) => switch (status) {
    OfferStatus.pendingApproval => l10n.offerSentMessage(kind.name),
    OfferStatus.active => l10n.offerOnlineMessage,
    OfferStatus.paused => l10n.offerPausedMessage,
    OfferStatus.ended => l10n.offerEndedMessage,
    OfferStatus.draft || OfferStatus.rejected => l10n.offerChangesSavedMessage,
  };
}
