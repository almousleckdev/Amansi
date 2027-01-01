import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/widgets/dish_chooser.dart';
import '../../application/table_place.dart';
import '../people_words.dart';
import '../providers/table_basket_provider.dart';
import '../providers/table_menu_provider.dart';
import 'table_order_screen.dart';

class TableMenuScreen extends ConsumerWidget {
  const TableMenuScreen({super.key, required this.place});

  final TablePlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = tableMenuProvider(place.locationId);
    final menu = ref.watch(provider);
    final basket = tableBasketProvider(place.basketKey);
    final dishes = ref.watch(basket).dishes;
    final canOrder = place.takesOrders && (menu.valueOrNull?.location.canOrder ?? true);
    final total = dishes.total?.format(l10n.localeName);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: place.restaurantName),
      bottomNavigationBar: canOrder
          ? BottomActionBar(
              loading: false,
              summary: total == null ? null : '${BookingStrings.of(context).dishes(dishes.count)}, $total',
              actionLabel: l10n.tableSeeMyOrder,
              onPressed: dishes.isEmpty
                  ? null
                  : () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: (_) => TableOrderScreen(place: place))),
            )
          : AmansiBottomBar(
              child: Text(
                place.takesOrders ? l10n.tableRestaurantClosed : l10n.tableOrderWithWaiter,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
      body: menu.when(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
        data: (menu) => DishChooser(
          menu: menu,
          selection: dishes,
          onAdd: canOrder ? ref.read(basket.notifier).add : null,
          onTakeOne: canOrder ? ref.read(basket.notifier).takeOne : null,
          header: Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AmansiTag(
                label: '${l10n.tableNumber(place.tableNumber)}, ${peopleWords(l10n, place.people)}',
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
