import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../application/set_menu.dart';
import '../../data/restaurant_menu_dto.dart';
import 'set_menu_card.dart';

class SetMenuOffers extends ConsumerWidget {
  const SetMenuOffers({super.key, required this.menu});

  final RestaurantMenuDto menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = menu.location;
    final offers = ref.watch(locationOffersProvider(location.id)).valueOrNull;
    return Column(
      children: [
        for (final setMenu in SetMenu.among(offers?.dishPromotions ?? const [], menu.allProducts))
          Padding(
            key: Key('set-menu-${setMenu.promotion.id}'),
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
            child: SetMenuCard(
              menu: setMenu,
              locationId: location.id,
              canOrder: location.canOrder && setMenu.promotion.runsNow,
            ),
          ),
      ],
    );
  }
}
