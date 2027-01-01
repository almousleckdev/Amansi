import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/restaurant_location.dart';
import '../ordering_status_look.dart';
import '../providers/locations_provider.dart';
import 'ordering_status_sheet.dart';
import 'ordering_status_text.dart';

class OrderingStatusRow extends ConsumerStatefulWidget {
  const OrderingStatusRow({super.key, required this.location, required this.canChange});

  final RestaurantLocation location;
  final bool canChange;

  @override
  ConsumerState<OrderingStatusRow> createState() => _OrderingStatusRowState();
}

class _OrderingStatusRowState extends ConsumerState<OrderingStatusRow> with ApiActionRunner {
  Future<void> _change() async {
    final location = widget.location;
    final kitchen = ref.read(orderBoardProvider).valueOrNull?.kitchen ?? const [];
    final chosen = await OrderingStatusSheet.show(
      context,
      location: location,
      ordersInKitchen: kitchen.where((order) => order.locationName == location.name).length,
    );
    if (chosen == null || !mounted) return;
    await run(() => ref.read(locationsProvider.notifier).setStatus(location, chosen));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
    child: Row(
      children: [
        Expanded(
          child: TickingBuilder(
            builder: (context, now) =>
                OrderingStatusText(look: OrderingStatusLook.now(context, widget.location, operatingTime(now))),
          ),
        ),
        if (widget.canChange) ...[
          const SizedBox(width: AmansiSpacing.s),
          AmansiButton(
            label: AppLocalizations.of(context).orderingChangeAction,
            compact: true,
            pill: true,
            secondary: true,
            loading: busy,
            onPressed: _change,
          ),
        ],
      ],
    ),
  );
}
