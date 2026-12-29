import 'business_status.dart';

class VendorAccount {
  const VendorAccount({
    required this.businessName,
    required this.status,
    this.mustChangePassword = false,
    this.canResubmit = false,
    this.rejectionReason,
    this.statusReason,
  });

  factory VendorAccount.fromJson(Map<String, dynamic> json) => VendorAccount(
    businessName: json['businessDisplayName'] as String,
    status: BusinessStatus.fromApi(json['businessStatus'] as String),
    mustChangePassword: json['mustChangePassword'] as bool,
    canResubmit: json['businessCanResubmit'] as bool,
    rejectionReason: json['businessRejectionReason'] as String?,
    statusReason: json['businessStatusReason'] as String?,
  );

  final String businessName;
  final BusinessStatus status;
  final bool mustChangePassword;
  final bool canResubmit;
  final String? rejectionReason;
  final String? statusReason;
}
