import '../../account/data/vendor_account.dart';
import '../../account/data/vendor_permission.dart';
import 'team_member.dart';
import 'team_role.dart';

class TeamAuthority {
  const TeamAuthority(this._account);

  final VendorAccount _account;

  bool get canAdd => _account.can(VendorPermission.staffManage);

  bool get canAssignRoles => _account.can(VendorPermission.staffRoleAssign);

  bool isSelf(TeamMember member) => member.id == _account.staffId;

  bool canManage(TeamMember member) =>
      canAdd && member.role != TeamRole.owner && !isSelf(member) && (canAssignRoles || member.role == TeamRole.staff);
}
