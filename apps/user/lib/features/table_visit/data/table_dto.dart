import '../../home/data/storefront_location_dto.dart';

class TableDto {
  const TableDto({required this.number, required this.location, this.takesOrders = false});

  factory TableDto.fromJson(Map<String, dynamic> json) => TableDto(
    number: json['number'] as int,
    takesOrders: json['takesOrders'] as bool? ?? false,
    location: StorefrontLocationDto.fromJson(json['location'] as Map<String, dynamic>),
  );

  final int number;
  final bool takesOrders;
  final StorefrontLocationDto location;
}
