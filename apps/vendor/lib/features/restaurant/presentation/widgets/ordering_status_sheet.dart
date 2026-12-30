import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/location_status.dart';
import '../../data/restaurant_location.dart';
import '../ordering_status_look.dart';
import 'ordering_status_option.dart';

class OrderingStatusSheet extends StatefulWidget {
  const OrderingStatusSheet({super.key, required this.location, required this.ordersInKitchen});

  static Future<LocationStatus?> show(
    BuildContext context, {
    required RestaurantLocation location,
    required int ordersInKitchen,
  }) => showAmansiModalSheet(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => OrderingStatusSheet(location: location, ordersInKitchen: ordersInKitchen),
  );

  final RestaurantLocation location;
  final int ordersInKitchen;

  @override
  State<OrderingStatusSheet> createState() => _OrderingStatusSheetState();
}

class _OrderingStatusSheetState extends State<OrderingStatusSheet> {
  late LocationStatus _chosen = widget.location.status;

  String _actionLabel(AppLocalizations l10n) => switch (_chosen) {
    LocationStatus.open => l10n.orderingOpenAction,
    LocationStatus.paused => l10n.orderingPauseAction,
    LocationStatus.closed => l10n.orderingCloseAction,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showsKitchen = widget.ordersInKitchen > 0 && _chosen != LocationStatus.open;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s + AmansiSpacing.xs,
        children: [
          Text(
            l10n.orderingSheetTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
          ),
          Text(
            l10n.orderingSheetMessage(widget.location.name),
            style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
          ),
          for (final status in widget.location.status.choices)
            OrderingStatusOption(
              key: ValueKey(status),
              look: OrderingStatusLook.of(l10n, status),
              selected: status == _chosen,
              onTap: () => setState(() => _chosen = status),
            ),
          if (showsKitchen)
            Text(
              l10n.kitchenContinues(widget.ordersInKitchen),
              style: const TextStyle(fontSize: 14, color: AmansiColors.textPrimary),
            ),
          ActionButton(
            label: _actionLabel(l10n),
            onPressed: _chosen == widget.location.status ? null : () => Navigator.of(context).pop(_chosen),
          ),
        ],
      ),
    );
  }
}
