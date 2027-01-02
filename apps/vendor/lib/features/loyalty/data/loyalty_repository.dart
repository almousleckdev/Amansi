import 'loyalty_change.dart';
import 'loyalty_overview.dart';

abstract interface class LoyaltyRepository {
  Future<LoyaltyOverview> overview();

  Future<void> save(LoyaltyChange change);

  Future<void> replaceDish(String dishId, String replacementId);
}
