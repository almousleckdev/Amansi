import 'package:vendor_app/features/loyalty/data/loyalty_change.dart';
import 'package:vendor_app/features/loyalty/data/loyalty_overview.dart';
import 'package:vendor_app/features/loyalty/data/loyalty_programme.dart';
import 'package:vendor_app/features/loyalty/data/loyalty_repository.dart';

class FakeLoyaltyRepository implements LoyaltyRepository {
  LoyaltyOverview current = const LoyaltyOverview(
    programme: LoyaltyProgramme(active: true, visitsNeeded: 10, minimum: 3000, dishId: 'yassa', dishName: 'Yassa'),
    openCards: 38,
    giftsGiven: 4,
  );
  final List<LoyaltyChange> saved = [];
  final List<String> replacements = [];

  @override
  Future<LoyaltyOverview> overview() async => current;

  @override
  Future<void> save(LoyaltyChange change) async => saved.add(change);

  @override
  Future<void> replaceDish(String dishId, String replacementId) async => replacements.add('$dishId $replacementId');
}
