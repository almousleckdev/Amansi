import 'package:intl/intl.dart';

class MoneyDto {
  const MoneyDto({required this.amountMinorUnits, required this.currency});

  factory MoneyDto.zero(String currency) => MoneyDto(amountMinorUnits: 0, currency: currency);

  static MoneyDto? tryFromJson(Object? json) => json == null ? null : MoneyDto.fromJson(json as Map<String, dynamic>);

  factory MoneyDto.fromJson(Map<String, dynamic> json) =>
      MoneyDto(amountMinorUnits: (json['amountMinorUnits'] as num).toInt(), currency: json['currency'] as String);

  final int amountMinorUnits;
  final String currency;

  Map<String, dynamic> toJson() => {'amountMinorUnits': amountMinorUnits, 'currency': currency};

  MoneyDto operator +(MoneyDto other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot add $currency and ${other.currency}');
    }
    return MoneyDto(amountMinorUnits: amountMinorUnits + other.amountMinorUnits, currency: currency);
  }

  MoneyDto operator -(MoneyDto other) => this + other * -1;

  MoneyDto operator *(int factor) => MoneyDto(amountMinorUnits: amountMinorUnits * factor, currency: currency);

  String format(String localeName) => '${formatAmount(localeName)} $symbol';

  String formatWithCode(String localeName) => '${formatAmount(localeName)} $currency';

  String formatSigned(String localeName, {required bool credit}) =>
      '${credit ? '+' : '−'}${formatWithCode(localeName)}';

  String formatAmount(String localeName) => NumberFormat.decimalPattern(localeName).format(amountMinorUnits);

  String get symbol => currency == 'XOF' ? 'FCFA' : currency;

  @override
  bool operator ==(Object other) =>
      other is MoneyDto && other.amountMinorUnits == amountMinorUnits && other.currency == currency;

  @override
  int get hashCode => Object.hash(amountMinorUnits, currency);
}
