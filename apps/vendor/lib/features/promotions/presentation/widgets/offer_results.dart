import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_record.dart';
import '../words/offer_amount.dart';

class OfferResults extends StatelessWidget {
  const OfferResults({super.key, required this.record});

  final OfferRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AmansiFactRow(label: l10n.offerUsesFact, value: '${record.uses}'),
        AmansiFactRow(label: l10n.offerAmountGivenFact, value: offerAmount(record.amountGiven, l10n.localeName)),
        if (record.sales case final sales?)
          AmansiFactRow(label: l10n.offerSalesFact, value: offerAmount(sales, l10n.localeName)),
        if (record.newCustomers case final customers?)
          AmansiFactRow(label: l10n.offerNewCustomersFact, value: '$customers'),
      ],
    );
  }
}
