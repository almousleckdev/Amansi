import 'package:amansi_network/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/team/data/api_team_repository.dart';
import 'package:vendor_app/features/team/data/team_authority.dart';
import 'package:vendor_app/features/team/data/team_member.dart';
import 'package:vendor_app/features/team/data/team_role.dart';

void main() {
  test('every change has its own call', () async {
    final server = RecordingHttpAdapter();
    final team = ApiTeamRepository(server.client);
    await team.add(phoneNumber: '+22370000009', password: 'provisoire', role: TeamRole.staff);
    await team.changeRole('1', TeamRole.manager);
    await team.setActive('1', active: false);
    await team.setActive('1', active: true);
    await team.resetPassword('1', 'provisoire');
    await team.remove('1');

    expect(server.requests.map((request) => '${request.method} ${request.path}'), [
      'POST /api/v1/vendor/staff',
      'PUT /api/v1/vendor/staff/1/role',
      'POST /api/v1/vendor/staff/1/deactivate',
      'POST /api/v1/vendor/staff/1/reactivate',
      'POST /api/v1/vendor/staff/1/reset-password',
      'DELETE /api/v1/vendor/staff/1',
    ]);
    expect(server.requests.first.body, {
      'phoneNumber': '+22370000009',
      'password': 'provisoire',
      'role': 'STAFF',
      'locationScope': {'type': 'ALL'},
    });
    expect(server.requests[1].body, {'role': 'MANAGER'});
  });

  group('who may manage whom', () {
    TeamMember member(TeamRole role) =>
        TeamMember(id: role.name, phoneNumber: '+22370000001', role: role, active: true);

    TeamAuthority signedInAs(TeamRole role, Set<VendorPermission> permissions) => TeamAuthority(
      VendorAccount(
        staffId: role.name,
        businessName: 'Chez Awa',
        status: BusinessStatus.active,
        permissions: permissions,
      ),
    );

    List<TeamRole> managed(TeamAuthority authority) =>
        TeamRole.values.where((role) => authority.canManage(member(role))).toList();

    test('the owner manages everyone else', () {
      final owner = signedInAs(TeamRole.owner, {...VendorPermission.values});
      expect(managed(owner), [TeamRole.manager, TeamRole.staff]);
    });

    test('a manager manages staff only', () {
      final manager = signedInAs(TeamRole.manager, {VendorPermission.staffRead, VendorPermission.staffManage});
      expect(managed(manager), [TeamRole.staff]);
      expect(manager.canAssignRoles, isFalse);
    });

    test('staff manage nobody', () {
      final staff = signedInAs(TeamRole.staff, {VendorPermission.orderUpdate});
      expect(managed(staff), isEmpty);
      expect(staff.canAdd, isFalse);
    });
  });
}
