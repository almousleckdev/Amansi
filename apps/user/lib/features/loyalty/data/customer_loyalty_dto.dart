import '../../../core/json/json_list_reader.dart';
import 'loyalty_card_dto.dart';
import 'loyalty_gift_dto.dart';

class CustomerLoyaltyDto {
  const CustomerLoyaltyDto({required this.cards, required this.gifts});

  factory CustomerLoyaltyDto.fromJson(Map<String, dynamic> json) => CustomerLoyaltyDto(
    cards: readObjectList(json['cards'], LoyaltyCardDto.fromJson),
    gifts: readObjectList(json['gifts'], LoyaltyGiftDto.fromJson),
  );

  final List<LoyaltyCardDto> cards;
  final List<LoyaltyGiftDto> gifts;

  bool get isEmpty => cards.isEmpty && gifts.isEmpty;
}
