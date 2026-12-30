import 'business_status.dart';
import 'vendor_permission.dart';

class VendorAccount {
  const VendorAccount({
    required this.businessName,
    required this.status,
    this.permissions = const {},
    this.mustChangePassword = false,
    this.canResubmit = false,
    this.rejectionReason,
    this.statusReason,
  });

  factory VendorAccount.fromJson(Map<String, dynamic> json) => VendorAccount(
    businessName: json['businessDisplayName'] as String,
    status: BusinessStatus.fromApi(json['businessStatus'] as String),
    permissions: VendorPermission.known(json['permissions'] as List<dynamic>),
    mustChangePassword: json['mustChangePassword'] as bool,
    canResubmit: json['businessCanResubmit'] as bool,
    rejectionReason: json['businessRejectionReason'] as String?,
    statusReason: json['businessStatusReason'] as String?,
  );

  final String businessName;
  final BusinessStatus status;
  final Set<VendorPermission> permissions;
  final bool mustChangePassword;
  final bool canResubmit;
  final String? rejectionReason;
  final String? statusReason;

  bool can(VendorPermission permission) => permissions.contains(permission);
}
