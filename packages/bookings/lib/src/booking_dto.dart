import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'occasion.dart';
import 'booking_status.dart';
import 'booking_item_dto.dart';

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
    this.unanswered = false,
    this.addedByRestaurant = false,
    this.confirmedByCustomer = false,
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
    unanswered: json['unanswered'] as bool? ?? false,
    addedByRestaurant: json['addedByRestaurant'] as bool? ?? false,
    confirmedByCustomer: json['confirmedByCustomer'] as bool? ?? false,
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
  final bool unanswered;
  final bool addedByRestaurant;
  final bool confirmedByCustomer;
  final List<BookingItemDto> items;
  final MoneyDto estimatedTotal;
  final DateTime createdAt;

  int get dishCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool canBeConfirmedAt(DateTime now) =>
      status == BookingStatus.accepted && !confirmedByCustomer && startsAt.isAfter(now);

  bool isOpenAt(DateTime now) => status.isOpen && startsAt.isAfter(now);
}
