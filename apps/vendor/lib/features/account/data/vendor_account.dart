import '../../team/data/team_role.dart';
import 'business_status.dart';
import 'vendor_permission.dart';

class VendorAccount {
  const VendorAccount({
    required this.staffId,
    required this.businessName,
    required this.status,
    this.isOwner = false,
    this.permissions = const {},
    this.mustChangePassword = false,
    this.canResubmit = false,
    this.rejectionReason,
    this.statusReason,
    this.logoUrl,
  });

  factory VendorAccount.fromJson(Map<String, dynamic> json) => VendorAccount(
    staffId: json['staffAccountId'] as String,
    businessName: json['businessDisplayName'] as String,
    status: BusinessStatus.fromApi(json['businessStatus'] as String),
    isOwner: TeamRole.fromApi(json['role'] as String) == TeamRole.owner,
    permissions: VendorPermission.known(json['permissions'] as List<dynamic>),
    mustChangePassword: json['mustChangePassword'] as bool,
    canResubmit: json['businessCanResubmit'] as bool,
    rejectionReason: json['businessRejectionReason'] as String?,
    statusReason: json['businessStatusReason'] as String?,
    logoUrl: json['businessLogoUrl'] as String?,
  );

  final String staffId;
  final String businessName;
  final BusinessStatus status;
  final bool isOwner;
  final Set<VendorPermission> permissions;
  final bool mustChangePassword;
  final bool canResubmit;
  final String? rejectionReason;
  final String? statusReason;
  final String? logoUrl;

  bool can(VendorPermission permission) => permissions.contains(permission);
}
