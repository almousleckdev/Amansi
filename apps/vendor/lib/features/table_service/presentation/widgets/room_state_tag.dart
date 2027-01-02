import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/room_table_state.dart';

class RoomStateTag extends StatelessWidget {
  const RoomStateTag({super.key, required this.state});

  final RoomTableState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      RoomTableState.toConfirm => AmansiTag(label: l10n.tableToConfirm),
      RoomTableState.wantsToPayCash => AmansiTag(label: l10n.tableWantsToPayCash),
      RoomTableState.cooking => AmansiStatusPill(label: l10n.tableCooking, tone: AmansiStatusTone.neutral),
      RoomTableState.toCollect => AmansiStatusPill(label: l10n.tableToCollect, tone: AmansiStatusTone.positive),
      RoomTableState.payingInApp => AmansiStatusPill(label: l10n.tablePayingInApp, tone: AmansiStatusTone.positive),
      RoomTableState.readyToFree => AmansiStatusPill(label: l10n.tableReadyToFree, tone: AmansiStatusTone.positive),
    };
  }
}
