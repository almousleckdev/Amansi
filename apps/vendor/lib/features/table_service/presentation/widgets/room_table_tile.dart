import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/room_table_state.dart';
import '../../data/table_visit.dart';

class RoomTableTile extends StatelessWidget {
  const RoomTableTile({super.key, required this.table, required this.visit, required this.onOpen});

  final BookingTable table;
  final TableVisit? visit;
  final VoidCallback? onOpen;

  RoomTableState get _state => visit?.state ?? RoomTableState.free;

  Color get _background => switch (_state) {
    RoomTableState.free => AmansiColors.surface,
    RoomTableState.toConfirm => AmansiColors.accent,
    RoomTableState.cooking => AmansiColors.primary,
    RoomTableState.toCollect => AmansiColors.accent.withValues(alpha: 0.25),
    RoomTableState.readyToFree => AmansiColors.success.withValues(alpha: 0.12),
  };

  Color get _foreground => _state == RoomTableState.cooking ? AmansiColors.surface : AmansiColors.textPrimary;

  String _stateLabel(AppLocalizations l10n) => switch (_state) {
    RoomTableState.free => l10n.tableFree,
    RoomTableState.toConfirm => l10n.tableToConfirm,
    RoomTableState.cooking => l10n.tableCooking,
    RoomTableState.toCollect => l10n.tableToCollect,
    RoomTableState.readyToFree => l10n.tableReadyToFree,
  };

  String _detail(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visit = this.visit;
    if (visit == null) return l10n.placesCount(table.seats);
    return switch (_state) {
      RoomTableState.toConfirm => visit.toConfirm.format(l10n.localeName),
      _ when visit.owesCash => l10n.stillToCollect(visit.dueInCash.format(l10n.localeName)),
      _ => BookingStrings.of(context).guests(visit.partySize),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = TableOrderStrings.of(context).table(table.number);
    return Semantics(
      button: onOpen != null,
      child: AmansiTappable(
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          decoration: BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _state == RoomTableState.free ? AmansiColors.shimmerBase : _background),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _foreground),
              ),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                _stateLabel(l10n),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _foreground),
              ),
              Text(_detail(context), style: TextStyle(fontSize: 13, color: _foreground)),
            ],
          ),
        ),
      ),
    );
  }
}
