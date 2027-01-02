import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_moment_row.dart';
import 'party_request.dart';
import 'party_status_pill.dart';
import 'strings/booking_strings.dart';

class PartySummaryCard extends StatelessWidget {
  const PartySummaryCard({
    super.key,
    required this.party,
    required this.title,
    this.subtitle,
    required this.statusLabel,
    this.showMessage = true,
    this.onTap,
  });

  final PartyRequest party;
  final String title;
  final String? subtitle;
  final String statusLabel;
  final bool showMessage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return AmansiTappable(
      onTap: onTap,
      child: AmansiSectionCard(
        title: title,
        subtitle: subtitle,
        trailing: AmansiRowTrailing(
          child: PartyStatusPill(label: statusLabel, status: party.status),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AmansiSpacing.m,
          children: [
            BookingMomentRow(
              startsAt: party.startsAt,
              details: [strings.guests(party.partySize), strings.occasion(party.occasion)],
            ),
            if (showMessage)
              if (party.message case final message?) Text(message),
            if (party.reason case final reason?)
              Text(strings.reason(reason), style: const TextStyle(color: AmansiColors.danger, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
