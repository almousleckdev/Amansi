import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/subscription.dart';

class SubscriptionController extends RefreshableController<Subscription> {
  @override
  Future<Subscription> load() => ref.read(moneyRepositoryProvider).subscription();
}
