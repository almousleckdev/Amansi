import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class CashReport {
  const CashReport({
    required this.kept,
    required this.reversed,
    required this.collections,
    required this.leftUnpaid,
    required this.visitsLeftUnpaid,
  });

  factory CashReport.fromJson(Map<String, dynamic> json) {
    final currency = json['currency'] as String;
    MoneyDto money(String field) => MoneyDto(amountMinorUnits: (json[field] as num).toInt(), currency: currency);
    return CashReport(
      kept: money('kept'),
      reversed: money('reversed'),
      collections: (json['collections'] as num).toInt(),
      leftUnpaid: money('leftUnpaid'),
      visitsLeftUnpaid: (json['visitsLeftUnpaid'] as num).toInt(),
    );
  }

  final MoneyDto kept;
  final MoneyDto reversed;
  final int collections;
  final MoneyDto leftUnpaid;
  final int visitsLeftUnpaid;

  bool get isEmpty => collections == 0 && visitsLeftUnpaid == 0;
}
