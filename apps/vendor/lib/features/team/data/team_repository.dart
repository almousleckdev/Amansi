import 'team_member.dart';
import 'team_role.dart';

abstract interface class TeamRepository {
  Future<List<TeamMember>> list();

  Future<void> add({required String phoneNumber, required String password, required TeamRole role});

  Future<void> changeRole(String memberId, TeamRole role);

  Future<void> setActive(String memberId, {required bool active});

  Future<void> resetPassword(String memberId, String password);

  Future<void> remove(String memberId);
}
