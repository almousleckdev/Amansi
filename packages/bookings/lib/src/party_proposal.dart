import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'booking_table.dart';

class PartyProposal {
  const PartyProposal({
    required this.id,
    required this.startsAt,
    required this.included,
    this.pricePerPerson,
    required this.wholeAddress,
    this.tables = const [],
    required this.validUntil,
  });

  factory PartyProposal.fromJson(Map<String, dynamic> json) => PartyProposal(
    id: json['id'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    included: json['included'] as String,
    pricePerPerson: MoneyDto.tryFromJson(json['pricePerPerson']),
    wholeAddress: json['wholeAddress'] as bool,
    tables: BookingTable.listFromJson(json['tables']),
    validUntil: DateTime.parse(json['validUntil'] as String),
  );

  static PartyProposal? tryFromJson(Object? json) =>
      json == null ? null : PartyProposal.fromJson(json as Map<String, dynamic>);

  static const longestIncluded = 500;

  final String id;
  final DateTime startsAt;
  final String included;
  final MoneyDto? pricePerPerson;
  final bool wholeAddress;
  final List<BookingTable> tables;
  final DateTime validUntil;
}
