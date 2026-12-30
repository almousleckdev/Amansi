import 'business_details.dart';

class BusinessProfile {
  const BusinessProfile({required this.legalName, required this.details, this.logoUrl, this.coverUrl});

  factory BusinessProfile.fromJson(Map<String, dynamic> json) => BusinessProfile(
    legalName: json['legalName'] as String,
    details: BusinessDetails(
      displayName: json['displayName'] as String,
      description: json['description'] as String?,
      phoneNumber: json['businessPhoneNumber'] as String,
      email: json['businessEmail'] as String,
    ),
    logoUrl: json['logoUrl'] as String?,
    coverUrl: json['coverImageUrl'] as String?,
  );

  final String legalName;
  final BusinessDetails details;
  final String? logoUrl;
  final String? coverUrl;
}
