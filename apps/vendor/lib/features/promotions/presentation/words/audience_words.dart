import '../../../../l10n/generated/app_localizations.dart';
import '../../data/promotion_audience.dart';

extension AudienceWords on PromotionAudience {
  String label(AppLocalizations l10n) => switch (this) {
    PromotionAudience.everyone => l10n.everyoneChoice,
    PromotionAudience.newCustomers => l10n.newCustomersChoice,
  };
}
