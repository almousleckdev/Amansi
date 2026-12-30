import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/team_member.dart';
import '../team_role_label.dart';

class TeamMemberRow extends StatelessWidget {
  const TeamMemberRow({super.key, required this.member, required this.isSelf, required this.onTap});

  final TeamMember member;
  final bool isSelf;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = teamRoleLabel(l10n, member.role);
    return AmansiListTile(
      leading: const AmansiIconBadge(icon: AmansiIcons.profile),
      title: Text(localDigitsOf(member.phoneNumber)),
      subtitle: Text(isSelf ? l10n.memberSelf(role) : role),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!member.active) AmansiStatusPill(label: l10n.memberInactive, tone: AmansiStatusTone.negative),
          if (onTap != null) const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted),
        ],
      ),
      onTap: onTap,
    );
  }
}
