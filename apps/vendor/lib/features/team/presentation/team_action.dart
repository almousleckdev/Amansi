import '../../../l10n/generated/app_localizations.dart';
import '../data/team_authority.dart';
import '../data/team_member.dart';
import '../data/team_role.dart';

enum TeamAction {
  makeManager,
  makeStaff,
  resetPassword,
  deactivate,
  reactivate,
  remove;

  static List<TeamAction> allowed(TeamAuthority authority, TeamMember member) => [
    if (authority.canAssignRoles) member.role == TeamRole.staff ? makeManager : makeStaff,
    resetPassword,
    if (member.active) deactivate else reactivate,
    remove,
  ];

  bool get isDestructive => this == deactivate || this == remove;

  String label(AppLocalizations l10n) => switch (this) {
    makeManager => l10n.makeManagerAction,
    makeStaff => l10n.makeStaffAction,
    resetPassword => l10n.resetPasswordAction,
    deactivate => l10n.deactivateMemberAction,
    reactivate => l10n.reactivateMemberAction,
    remove => l10n.removeMemberAction,
  };

  String question(AppLocalizations l10n, String phone) => switch (this) {
    makeManager => l10n.makeManagerTitle(phone),
    makeStaff => l10n.makeStaffTitle(phone),
    resetPassword => l10n.resetPasswordTitle,
    deactivate => l10n.deactivateMemberTitle(phone),
    reactivate => l10n.reactivateMemberTitle(phone),
    remove => l10n.removeMemberTitle(phone),
  };

  String consequence(AppLocalizations l10n, String phone) => switch (this) {
    makeManager => l10n.managerRoleMessage,
    makeStaff => l10n.staffRoleMessage,
    resetPassword => l10n.resetPasswordMessage(phone),
    deactivate => l10n.deactivateMemberMessage,
    reactivate => l10n.reactivateMemberMessage,
    remove => l10n.removeMemberMessage,
  };
}
