import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class PartyOffer {
  const PartyOffer({
    required this.startsAt,
    required this.included,
    this.pricePerPerson,
    required this.wholeAddress,
    this.tableIds = const [],
  });

  final DateTime startsAt;
  final String included;
  final int? pricePerPerson;
  final bool wholeAddress;
  final List<String> tableIds;

  Map<String, dynamic> toJson() => {
    'time': formatOperatingTime(startsAt),
    'included': included,
    'pricePerPersonMinorUnits': ?pricePerPerson,
    'wholeAddress': wholeAddress,
    'tableIds': tableIds,
  };
}
