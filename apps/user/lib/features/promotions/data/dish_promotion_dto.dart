import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DishPromotionDto {
  const DishPromotionDto({
    required this.id,
    required this.name,
    required this.kind,
    required this.value,
    required this.newCustomersOnly,
    required this.validUntil,
    required this.runsNow,
    this.itemIds = const [],
    this.minimumOrder,
    this.activeDays = const [],
    this.activeFrom,
    this.activeUntil,
  });

  factory DishPromotionDto.fromJson(Map<String, dynamic> json) => DishPromotionDto(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: DiscountKind.fromApi(json['kind'] as String),
    value: (json['value'] as num).toInt(),
    minimumOrder: (json['minimumOrder'] as num?)?.toInt(),
    newCustomersOnly: json['newCustomersOnly'] as bool,
    validUntil: DateTime.parse(json['validUntil'] as String),
    runsNow: json['runsNow'] as bool,
    itemIds: (json['itemIds'] as List? ?? const []).cast<String>(),
    activeDays: [for (final day in json['activeDays'] as List? ?? const []) _weekdays.indexOf(day as String) + 1]
      ..sort(),
    activeFrom: _hourAndMinute(json['activeFrom']),
    activeUntil: _hourAndMinute(json['activeUntil']),
  );

  static const _weekdays = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

  final String id;
  final String name;
  final DiscountKind kind;
  final int value;
  final int? minimumOrder;
  final bool newCustomersOnly;
  final DateTime validUntil;
  final bool runsNow;
  final List<String> itemIds;
  final List<int> activeDays;
  final String? activeFrom;
  final String? activeUntil;

  static String? _hourAndMinute(Object? time) => time == null ? null : (time as String).substring(0, 5);
}
