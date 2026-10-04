import '../../../core/money/money_dto.dart';

enum Occasion {
  dinner('DINNER'),
  lunch('LUNCH'),
  birthday('BIRTHDAY'),
  anniversary('ANNIVERSARY'),
  business('BUSINESS'),
  other('OTHER');

  const Occasion(this.apiValue);

  final String apiValue;

  static Occasion parse(String value) => values.firstWhere((occasion) => occasion.apiValue == value);
}

enum BookingStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  declined('DECLINED'),
  cancelled('CANCELLED');

  const BookingStatus(this.apiValue);

  final String apiValue;

  bool get isOpen => this == pending || this == accepted;

  static BookingStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}

class SlotDto {
  const SlotDto({required this.startsAt, required this.available, required this.remainingSeats});

  factory SlotDto.fromJson(Map<String, dynamic> json) => SlotDto(
        startsAt: DateTime.parse(json['startsAt'] as String),
        available: json['available'] as bool,
        remainingSeats: (json['remainingSeats'] as num).toInt(),
      );

  final DateTime startsAt;
  final bool available;
  final int remainingSeats;
}

class BookingItemDto {
  const BookingItemDto({
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.optionIds,
    required this.optionNames,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory BookingItemDto.fromJson(Map<String, dynamic> json) => BookingItemDto(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        imageUrl: json['imageUrl'] as String?,
        optionIds: _optionField(json, 'id'),
        optionNames: _optionField(json, 'name'),
        quantity: (json['quantity'] as num).toInt(),
        unitPrice: MoneyDto.fromJson(json['unitPrice'] as Map<String, dynamic>),
        lineTotal: MoneyDto.fromJson(json['lineTotal'] as Map<String, dynamic>),
      );

  static List<String> _optionField(Map<String, dynamic> json, String field) =>
      (json['options'] as List).map((option) => (option as Map<String, dynamic>)[field] as String).toList();

  final String productId;
  final String productName;
  final String? imageUrl;
  final List<String> optionIds;
  final List<String> optionNames;
  final int quantity;
  final MoneyDto unitPrice;
  final MoneyDto lineTotal;
}

class BookingDto {
  const BookingDto({
    required this.id,
    required this.locationId,
    required this.locationName,
    required this.businessDisplayName,
    required this.startsAt,
    required this.partySize,
    required this.occasion,
    this.note,
    required this.contactPhone,
    required this.status,
    this.reason,
    required this.items,
    required this.estimatedTotal,
    required this.createdAt,
  });

  factory BookingDto.fromJson(Map<String, dynamic> json) => BookingDto(
        id: json['id'] as String,
        locationId: json['locationId'] as String,
        locationName: json['locationName'] as String,
        businessDisplayName: json['businessDisplayName'] as String,
        startsAt: DateTime.parse(json['startsAt'] as String),
        partySize: (json['partySize'] as num).toInt(),
        occasion: Occasion.parse(json['occasion'] as String),
        note: json['note'] as String?,
        contactPhone: json['contactPhone'] as String,
        status: BookingStatus.parse(json['status'] as String),
        reason: json['reason'] as String?,
        items: (json['items'] as List).map((item) => BookingItemDto.fromJson(item as Map<String, dynamic>)).toList(),
        estimatedTotal: MoneyDto.fromJson(json['estimatedTotal'] as Map<String, dynamic>),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  final String id;
  final String locationId;
  final String locationName;
  final String businessDisplayName;
  final DateTime startsAt;
  final int partySize;
  final Occasion occasion;
  final String? note;
  final String contactPhone;
  final BookingStatus status;
  final String? reason;
  final List<BookingItemDto> items;
  final MoneyDto estimatedTotal;
  final DateTime createdAt;
}
