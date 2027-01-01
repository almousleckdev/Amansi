import 'package:amansi_network/amansi_network.dart';

import 'referral_item_dto.dart';

class ReferralsPageDto extends ApiPage<ReferralItemDto> {
  const ReferralsPageDto({required super.items, required super.page, required super.size, required super.total});

  ReferralsPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, ReferralItemDto.fromJson);
}
