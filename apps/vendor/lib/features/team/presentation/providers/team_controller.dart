import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/team_member.dart';
import '../../data/team_repository.dart';

class TeamController extends RefreshableController<List<TeamMember>> {
  @override
  Future<List<TeamMember>> load() => ref.read(teamRepositoryProvider).list();

  Future<void> apply(Future<void> Function(TeamRepository team) send) =>
      changeAndReload(() => send(ref.read(teamRepositoryProvider)));
}
