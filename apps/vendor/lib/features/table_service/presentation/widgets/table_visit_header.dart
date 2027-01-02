import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import 'room_state_tag.dart';

class TableVisitHeader extends StatelessWidget {
  const TableVisitHeader({super.key, required this.visit, required this.now});

  final TableVisit visit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final closedAt = visit.closedAt;
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AmansiAvatar(imageUrl: visit.customer?.avatarUrl, size: 48, backgroundColor: AmansiColors.surfaceMuted),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.customer?.name ?? l10n.unknownCustomer,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    MutedNote(
                      l10n.visitSummary(
                        BookingStrings.of(context).guests(visit.partySize),
                        formatOperatingTime(visit.openedAt),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (visit.state.isPaying) ...[
            const AmansiDivider(spacing: AmansiSpacing.m),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RoomStateTag(state: visit.state),
            ),
          ],
          if (closedAt != null) ...[
            const AmansiDivider(spacing: AmansiSpacing.m),
            AmansiFactRow(label: l10n.visitEndedFact, value: amansiMomentLabel(context, closedAt, now)),
          ],
        ],
      ),
    );
  }
}
