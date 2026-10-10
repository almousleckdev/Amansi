import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/referral_item_dto.dart';
import '../../data/referral_status.dart';

class ReferralHistoryTile extends StatelessWidget {
  const ReferralHistoryTile({super.key, required this.item});

  static const statusKey = Key('referral_status');

  final ReferralItemDto item;

  (String, Color) _status(AppLocalizations l10n) => switch (item.status) {
    ReferralStatus.pending => (l10n.inviteStatusPending, AmansiColors.textMuted),
    ReferralStatus.registered => (l10n.inviteStatusRegistered, AmansiColors.accentDeep),
    ReferralStatus.qualified => (l10n.inviteStatusQualified, AmansiColors.accentDeep),
    ReferralStatus.rewarded => (l10n.inviteStatusRewarded, AmansiColors.success),
    ReferralStatus.rejected => (l10n.inviteStatusRejected, AmansiColors.danger),
    ReferralStatus.expired => (l10n.inviteStatusExpired, AmansiColors.textMuted),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final (label, color) = _status(l10n);
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Row(
        children: [
          const AmansiAvatar(imageUrl: null, size: 40, backgroundColor: AmansiColors.surfaceMuted),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.friendFirstName ?? l10n.inviteFriendFallback,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Text(
                  label,
                  key: statusKey,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
          ),
          Text(
            DateFormat.MMMd(locale).format(item.attachedAt.toLocal()),
            style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
          ),
        ],
      ),
    );
  }
}
