import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'party_status.dart';

class PartyStatusPill extends StatelessWidget {
  const PartyStatusPill({super.key, required this.label, required this.status});

  final String label;
  final PartyStatus status;

  @override
  Widget build(BuildContext context) => AmansiStatusPill(
    label: label,
    tone: switch (status) {
      PartyStatus.accepted => AmansiStatusTone.positive,
      PartyStatus.declined || PartyStatus.cancelled || PartyStatus.expired => AmansiStatusTone.negative,
      PartyStatus.waiting || PartyStatus.proposed => AmansiStatusTone.neutral,
    },
  );
}
