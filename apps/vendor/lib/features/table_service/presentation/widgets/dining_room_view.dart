import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../bookings/presentation/screens/dining_tables_screen.dart';
import '../../../bookings/presentation/widgets/dining_tables_card.dart';
import '../../data/dining_room.dart';
import '../open_table_visit.dart';
import '../providers/dining_room_provider.dart';
import '../screens/closed_visits_screen.dart';
import 'room_figures_card.dart';
import 'table_ordering_card.dart';
import 'taken_table_card.dart';

class DiningRoomView extends ConsumerStatefulWidget {
  const DiningRoomView({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<DiningRoomView> createState() => _DiningRoomViewState();
}

class _DiningRoomViewState extends ConsumerState<DiningRoomView> with PeriodicRefresh {
  @override
  Duration get refreshInterval => const Duration(seconds: 5);

  @override
  void refreshFromServer() {
    final provider = diningRoomProvider(widget.locationId);
    if (ref.read(appInForegroundProvider)() && !ref.read(provider).isLoading) ref.invalidate(provider);
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  List<Widget> _room(DiningRoom room) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    final manages = account?.can(VendorPermission.locationManage) ?? false;
    if (room.tables.isEmpty) {
      return [
        AmansiEmptyState(
          icon: AmansiIcons.table,
          title: l10n.noRoomTablesTitle,
          message: l10n.noRoomTablesMessage,
          actionLabel: manages ? l10n.addTablesTitle : null,
          onAction: manages ? () => _open(DiningTablesScreen(locationId: widget.locationId)) : null,
        ),
      ];
    }
    final free = room.freeTables;
    return [
      if (!room.takesOrders) ...[
        if (manages) TableOrderingCard(locationId: widget.locationId) else MutedNote(l10n.tableOrderingOffNote),
        const SizedBox(height: AmansiSpacing.m),
      ],
      RoomFiguresCard(room: room),
      const SizedBox(height: AmansiSpacing.m),
      for (final visit in room.takenTables) ...[
        TakenTableCard(key: ValueKey(visit.tableId), visit: visit, onOpen: () => openTableVisit(context, visit.id)),
        const SizedBox(height: AmansiSpacing.m),
      ],
      if (free.isNotEmpty) ...[
        DiningTablesCard(
          title: l10n.freeTablesTitle,
          subtitle: l10n.tablesSummary(free.length, free.fold(0, (seats, table) => seats + table.table.seats)),
          tables: free,
        ),
        const SizedBox(height: AmansiSpacing.m),
      ],
      AmansiSectionCard(
        child: AmansiMenuRow(
          icon: AmansiIcons.history,
          title: l10n.closedVisitsTitle,
          onTap: () => _open(const ClosedVisitsScreen()),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final provider = diningRoomProvider(widget.locationId);
    return ref
        .watch(provider)
        .when(
          skipError: true,
          loading: () => const ShimmerListView(),
          error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(provider)),
          data: (room) => AmansiRefreshableList(
            onRefresh: () => ref.refresh(provider.future),
            padding: const EdgeInsets.all(AmansiSpacing.m),
            children: _room(room),
          ),
        );
  }
}
