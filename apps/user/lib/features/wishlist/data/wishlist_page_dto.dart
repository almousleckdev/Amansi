import 'package:amansi_network/amansi_network.dart';

import 'wishlist_entry_dto.dart';

class WishlistPageDto extends ApiPage<WishlistEntryDto> {
  const WishlistPageDto({required super.items, required super.page, required super.size, required super.total});

  WishlistPageDto.fromJson(Map<String, dynamic> json) : super.fromJson(json, WishlistEntryDto.fromJson);
}
