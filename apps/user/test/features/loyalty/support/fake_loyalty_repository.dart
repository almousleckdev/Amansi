import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/loyalty/data/customer_loyalty_dto.dart';
import 'package:user_app/features/loyalty/data/loyalty_card_dto.dart';
import 'package:user_app/features/loyalty/data/loyalty_gift_dto.dart';
import 'package:user_app/features/loyalty/data/loyalty_repository.dart';

class FakeLoyaltyRepository extends Fake implements LoyaltyRepository {
  FakeLoyaltyRepository({this.cards = const [], this.gifts = const []});

  final List<LoyaltyCardDto> cards;
  final List<LoyaltyGiftDto> gifts;

  @override
  Future<CustomerLoyaltyDto> mine() async => CustomerLoyaltyDto(cards: cards, gifts: gifts);
}
