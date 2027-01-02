import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/client_row.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_customer.dart';
import '../visit_day_words.dart';

class CustomerRow extends StatelessWidget {
  const CustomerRow({super.key, required this.customer, required this.now, required this.onTap});

  final RestaurantCustomer customer;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        child: ClientRow(
          name: customer.firstName,
          avatarUrl: customer.avatarUrl,
          detail: l10n.customerVisitsLine(
            l10n.visitsCount(customer.visits),
            visitDayWords(l10n, customer.lastVisitAt, now),
          ),
          contacts: [
            if (customer.giftReady) AmansiRowTrailing(child: AmansiTag(label: l10n.giftReadyTag)),
            const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
          ],
        ),
      ),
    );
  }
}
