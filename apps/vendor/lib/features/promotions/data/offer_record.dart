import 'offer_status.dart';

class OfferRecord {
  const OfferRecord({
    required this.id,
    required this.status,
    required this.pausedByPlatform,
    required this.uses,
    required this.amountGiven,
    this.sales,
    this.newCustomers,
    this.rejectionReason,
    this.pauseReason,
  });

  factory OfferRecord.fromJson(Map<String, dynamic> json) => OfferRecord(
    id: json['id'] as String,
    status: OfferStatus.fromApi(json['status'] as String),
    pausedByPlatform: json['pausedByPlatform'] as bool,
    uses: (json['uses'] as num).toInt(),
    amountGiven: (json['amountGiven'] as num).toInt(),
    sales: (json['sales'] as num?)?.toInt(),
    newCustomers: (json['newCustomers'] as num?)?.toInt(),
    rejectionReason: json['rejectionReason'] as String?,
    pauseReason: json['pauseReason'] as String?,
  );

  final String id;
  final OfferStatus status;
  final bool pausedByPlatform;
  final int uses;
  final int amountGiven;
  final int? sales;
  final int? newCustomers;
  final String? rejectionReason;
  final String? pauseReason;
}
