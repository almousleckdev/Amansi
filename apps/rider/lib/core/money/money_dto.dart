import 'package:intl/intl.dart';

class MoneyDto {
  const MoneyDto({required this.amountMinorUnits, required this.currency});

  factory MoneyDto.fromJson(Map<String, dynamic> json) =>
      MoneyDto(amountMinorUnits: (json['amountMinorUnits'] as num).toInt(), currency: json['currency'] as String);

  final int amountMinorUnits;
  final String currency;

  String format(String localeName) => '${formatAmount(localeName)} $currency';

  String formatSigned(String localeName, {required bool credit}) => '${credit ? '+' : '−'}${format(localeName)}';

  String formatAmount(String localeName) => NumberFormat.decimalPattern(localeName).format(amountMinorUnits);

  @override
  bool operator ==(Object other) =>
      other is MoneyDto && other.amountMinorUnits == amountMinorUnits && other.currency == currency;

  @override
  int get hashCode => Object.hash(amountMinorUnits, currency);
}
