import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'booking_extra.dart';

class ExtraOffer {
  const ExtraOffer({this.id, required this.name, required this.price, this.daysAhead = 0});

  factory ExtraOffer.fromJson(Map<String, dynamic> json) => ExtraOffer(
    id: json['id'] as String,
    name: json['name'] as String,
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
    daysAhead: (json['daysAhead'] as num).toInt(),
  );

  factory ExtraOffer.alreadyChosen(BookingExtra extra) =>
      ExtraOffer(id: extra.id, name: extra.name, price: extra.price);

  static List<ExtraOffer> listFromJson(Object? json) => [
    for (final offer in json as List<dynamic>) ExtraOffer.fromJson(offer as Map<String, dynamic>),
  ];

  static const most = 10;
  static const longestName = 60;
  static const mostDaysAhead = 14;

  final String? id;
  final String name;
  final MoneyDto price;
  final int daysAhead;

  bool canBeAskedFor(DateTime day, DateTime today) => !day.isBefore(today.add(Duration(days: daysAhead)));

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'name': name,
    'priceMinorUnits': price.amountMinorUnits,
    'daysAhead': daysAhead,
  };
}
