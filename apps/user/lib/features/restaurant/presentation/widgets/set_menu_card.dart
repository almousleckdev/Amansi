import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/presentation/promotion_label.dart';
import '../../application/set_menu.dart';
import '../actions/add_set_menu.dart';

class SetMenuCard extends ConsumerStatefulWidget {
  const SetMenuCard({super.key, required this.menu, required this.locationId, required this.canOrder});

  final SetMenu menu;
  final String locationId;
  final bool canOrder;

  @override
  ConsumerState<SetMenuCard> createState() => _SetMenuCardState();
}

class _SetMenuCardState extends ConsumerState<SetMenuCard> {
  bool _busy = false;

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      await addSetMenu(context, ref, locationId: widget.locationId, menu: widget.menu);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final menu = widget.menu;
    return AmansiSectionCard(
      title: menu.promotion.name,
      subtitle: menu.dishes.map((dish) => dish.name).join(' + '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AmansiSpacing.s,
        children: [
          AmansiPrice(
            amount: menu.price.formatAmount(localeName),
            symbol: menu.price.symbol,
            formerAmount: menu.formerPrice.formatAmount(localeName),
          ),
          Text(
            dishPromotionConditions(l10n, menu.promotion, localeName).join(', '),
            style: const TextStyle(fontSize: 12.5, color: AmansiColors.textMuted),
          ),
          if (widget.canOrder)
            AmansiButton(label: l10n.addSetMenuAction, compact: true, onPressed: _busy ? null : _add),
        ],
      ),
    );
  }
}
