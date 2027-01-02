import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TablePerson {
  const TablePerson({
    required this.id,
    required this.dishes,
    required this.dueInCash,
    required this.paid,
    this.name,
    this.avatarUrl,
    this.isMe = false,
    this.isPresent = true,
    this.canPay = false,
    this.cashAskedAt,
  });

  factory TablePerson.fromJson(Map<String, dynamic> json) => TablePerson(
    id: json['id'] as String,
    name: json['name'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    isMe: json['me'] as bool,
    isPresent: json['present'] as bool,
    dishes: (json['dishes'] as num).toInt(),
    dueInCash: MoneyDto.fromJson(json['dueInCash'] as Map<String, dynamic>),
    paid: MoneyDto.fromJson(json['paid'] as Map<String, dynamic>),
    canPay: json['canPay'] as bool,
    cashAskedAt: switch (json['cashAskedAt']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
  );

  static List<TablePerson> listFromJson(Object? json) => [
    for (final person in json as List<dynamic>? ?? const []) TablePerson.fromJson(person as Map<String, dynamic>),
  ];

  final String id;
  final String? name;
  final String? avatarUrl;
  final bool isMe;
  final bool isPresent;
  final int dishes;
  final MoneyDto dueInCash;
  final MoneyDto paid;
  final bool canPay;
  final DateTime? cashAskedAt;

  bool get owes => dueInCash.amountMinorUnits > 0;

  bool get hasPaid => !owes && paid.amountMinorUnits > 0;

  bool get waitsForCash => owes && cashAskedAt != null;
}
