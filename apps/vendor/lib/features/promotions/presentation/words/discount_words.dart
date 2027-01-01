import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/discount_terms.dart';
import 'offer_amount.dart';

extension DiscountWords on DiscountTerms {
  String describe(AppLocalizations l10n) => switch (kind) {
    DiscountKind.percentage => l10n.percentOffLabel(percentLabel(value, l10n.localeName)),
    DiscountKind.fixed => l10n.amountOffLabel(offerAmount(value, l10n.localeName)),
    DiscountKind.oneFree => l10n.oneFreeChoice,
    DiscountKind.setPrice => l10n.setMenuLabel(offerAmount(value, l10n.localeName)),
  };
}
