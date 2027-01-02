import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/taken_hours.dart';
import '../providers/table_watches_provider.dart';
import 'watch_table_actions.dart';

class WatchTableButton extends ConsumerWidget {
  const WatchTableButton({
    super.key,
    required this.locationId,
    required this.day,
    required this.partySize,
    required this.slots,
  });

  final String locationId;
  final DateTime day;
  final int partySize;
  final List<SlotDto> slots;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hours = TakenHours.of(slots, ref.watch(clockProvider)());
    if (hours == null) return const SizedBox.shrink();
    final watches = ref.watch(tableWatchesProvider).valueOrNull ?? const [];
    final isWatched = watches.any((watch) => watch.isFor(locationId, day));
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.m),
      child: AmansiButton(
        label: isWatched ? l10n.watchTableChange : l10n.watchTableAction,
        secondary: true,
        pill: true,
        onPressed: () => WatchTableActions(context, ref).watch(locationId, day, partySize, hours),
      ),
    );
  }
}
