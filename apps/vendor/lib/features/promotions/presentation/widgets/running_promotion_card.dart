import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/two_columns.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/widgets/figure_value.dart';
import '../../data/promotion.dart';
import '../words/offer_amount.dart';
import '../words/offer_words.dart';
import 'offer_status_pill.dart';

class RunningPromotionCard extends StatelessWidget {
  const RunningPromotionCard({super.key, required this.promotion, required this.onTap});

  final Promotion promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    final record = promotion.record;
    String? shown(int? value) => value == null ? null : numbers.format(value);
    return AmansiTappable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AmansiSpacing.m,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AmansiSpacing.s,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promotion.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.surface),
                      ),
                      Text(
                        promotion.summary(context),
                        style: const TextStyle(fontSize: 13, color: AmansiColors.surface),
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: const ShapeDecoration(color: AmansiColors.surface, shape: StadiumBorder()),
                  child: OfferStatusPill(offer: promotion),
                ),
              ],
            ),
            TwoColumns(
              children: [
                FigureValue(value: shown(record.uses), caption: l10n.promotionOrdersCaption(record.uses)),
                FigureValue(
                  value: shown(record.newCustomers),
                  caption: l10n.promotionNewCustomersCaption(record.newCustomers ?? 0),
                ),
                FigureValue(value: shown(record.sales), caption: l10n.promotionSalesCaption(offerCurrencySymbol)),
                FigureValue(value: shown(record.amountGiven), caption: l10n.promotionGivenCaption(offerCurrencySymbol)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
