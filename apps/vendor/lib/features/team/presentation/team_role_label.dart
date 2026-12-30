import '../../../l10n/generated/app_localizations.dart';
import '../data/team_role.dart';

String teamRoleLabel(AppLocalizations l10n, TeamRole role) => switch (role) {
  TeamRole.owner => l10n.ownerRole,
  TeamRole.manager => l10n.managerRole,
  TeamRole.staff => l10n.staffRole,
};
