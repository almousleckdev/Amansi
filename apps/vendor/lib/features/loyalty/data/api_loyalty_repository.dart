import 'package:amansi_network/amansi_network.dart';

import 'loyalty_change.dart';
import 'loyalty_overview.dart';
import 'loyalty_repository.dart';

class ApiLoyaltyRepository implements LoyaltyRepository {
  const ApiLoyaltyRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/loyalty';

  final ApiClient _client;

  @override
  Future<LoyaltyOverview> overview() async =>
      LoyaltyOverview.fromJson((await _client.get(_root)).data as Map<String, dynamic>);

  @override
  Future<void> save(LoyaltyChange change) => _client.put(_root, data: change.toJson());

  @override
  Future<void> replaceDish(String dishId, String replacementId) =>
      _client.post('$_root/dish-replacement', data: {'productId': dishId, 'replacementId': replacementId});
}
