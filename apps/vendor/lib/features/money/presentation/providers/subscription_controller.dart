import 'package:amansi_network/amansi_network.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/subscription.dart';

class SubscriptionController extends RefreshableController<Subscription> {
  @override
  Future<Subscription> load() => ref.read(moneyRepositoryProvider).subscription();
}
