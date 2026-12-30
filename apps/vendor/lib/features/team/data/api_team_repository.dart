import 'package:amansi_network/amansi_network.dart';

import 'team_member.dart';
import 'team_repository.dart';
import 'team_role.dart';

class ApiTeamRepository implements TeamRepository {
  const ApiTeamRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/staff';

  final ApiClient _client;

  @override
  Future<List<TeamMember>> list() async {
    final response = await _client.get(_root);
    return [for (final member in response.data as List<dynamic>) TeamMember.fromJson(member as Map<String, dynamic>)];
  }

  @override
  Future<void> add({required String phoneNumber, required String password, required TeamRole role}) => _client.post(
    _root,
    data: {
      'phoneNumber': phoneNumber,
      'password': password,
      'role': role.apiName,
      'locationScope': {'type': 'ALL'},
    },
  );

  @override
  Future<void> changeRole(String memberId, TeamRole role) =>
      _client.put('$_root/$memberId/role', data: {'role': role.apiName});

  @override
  Future<void> setActive(String memberId, {required bool active}) =>
      _client.post('$_root/$memberId/${active ? 'reactivate' : 'deactivate'}');

  @override
  Future<void> resetPassword(String memberId, String password) =>
      _client.post('$_root/$memberId/reset-password', data: {'password': password});

  @override
  Future<void> remove(String memberId) => _client.delete('$_root/$memberId');
}
