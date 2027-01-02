import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../booking/presentation/widgets/booking_actions.dart';
import '../../../orders/presentation/actions/reorder_action.dart';
import '../../../orders/presentation/providers/reordering_order_id_provider.dart';
import '../../../restaurant/application/past_dish.dart';
import '../../data/table_visit.dart';

class VisitAgainActions extends ConsumerWidget {
  const VisitAgainActions({super.key, required this.visit});

  final TableVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locationId = visit.restaurant.locationId;
    final dishes = PastDish.ofTable(visit.ordersIPaid.expand((order) => order.dishes));
    final ordering = ref.watch(reorderingOrderIdProvider) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [
        AmansiButton(
          label: l10n.bookAgainAction,
          secondary: true,
          onPressed: () =>
              BookingActions(context, ref, locationId: locationId).bookAgain(dishes, partySize: visit.partySize),
        ),
        AmansiButton(
          label: l10n.orderAgainAction,
          secondary: true,
          loading: ordering,
          onPressed: ordering ? null : () => orderAgain(context, id: visit.id, locationId: locationId, dishes: dishes),
        ),
      ],
    );
  }
}
