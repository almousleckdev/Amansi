import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';

class InviteWaitingView extends StatelessWidget {
  const InviteWaitingView({super.key, required this.nextInvitationAt});

  static const waitingKey = Key('invite_waiting');

  final DateTime nextInvitationAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMMd(Localizations.localeOf(context).languageCode).format(nextInvitationAt.toLocal());
    return Container(
      key: waitingKey,
      padding: const EdgeInsets.all(AmansiSpacing.l),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        children: [
          const AmansiIcon(AmansiIcons.time, size: 40, color: AmansiColors.textMuted),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            l10n.inviteNextAt(date),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
