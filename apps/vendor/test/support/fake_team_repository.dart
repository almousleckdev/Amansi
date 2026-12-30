import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/team/data/team_member.dart';
import 'package:vendor_app/features/team/data/team_repository.dart';
import 'package:vendor_app/features/team/data/team_role.dart';

class FakeTeamRepository implements TeamRepository {
  List<TeamMember> members = const [
    TeamMember(id: 'awa', phoneNumber: '+22370000001', role: TeamRole.owner, active: true),
    TeamMember(id: 'moussa', phoneNumber: '+22370000002', role: TeamRole.manager, active: true),
    TeamMember(id: 'fanta', phoneNumber: '+22370000003', role: TeamRole.staff, active: true),
  ];
  ApiException? failure;
  final List<String> changes = [];

  void _record(String entry) {
    if (failure case final failure?) throw failure;
    changes.add(entry);
  }

  void _replace(String memberId, {TeamRole? role, bool? active}) => members = [
    for (final member in members)
      member.id == memberId
          ? TeamMember(
              id: member.id,
              phoneNumber: member.phoneNumber,
              role: role ?? member.role,
              active: active ?? member.active,
            )
          : member,
  ];

  @override
  Future<List<TeamMember>> list() async => members;

  @override
  Future<void> add({required String phoneNumber, required String password, required TeamRole role}) async {
    _record('add $phoneNumber $password ${role.name}');
    members = [...members, TeamMember(id: phoneNumber, phoneNumber: phoneNumber, role: role, active: true)];
  }

  @override
  Future<void> changeRole(String memberId, TeamRole role) async {
    _record('${role.name} $memberId');
    _replace(memberId, role: role);
  }

  @override
  Future<void> setActive(String memberId, {required bool active}) async {
    _record('${active ? 'reactivate' : 'deactivate'} $memberId');
    _replace(memberId, active: active);
  }

  @override
  Future<void> resetPassword(String memberId, String password) async => _record('password $memberId $password');

  @override
  Future<void> remove(String memberId) async {
    _record('remove $memberId');
    members = [
      for (final member in members)
        if (member.id != memberId) member,
    ];
  }
}
