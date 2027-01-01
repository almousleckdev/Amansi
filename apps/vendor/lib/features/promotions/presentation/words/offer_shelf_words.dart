import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_shelf.dart';

extension OfferShelfWords on OfferShelf {
  String? title(AppLocalizations l10n) => switch (this) {
    OfferShelf.running => null,
    OfferShelf.soon => l10n.soonOffersTitle,
    OfferShelf.offline => l10n.offlineOffersTitle,
    OfferShelf.over => l10n.overOffersTitle,
  };
}
