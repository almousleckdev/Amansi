class DriverProfileDto {
  const DriverProfileDto({
    required this.status,
    required this.canResubmit,
    required this.submitted,
    this.statusReason,
    this.firstName,
    this.lastName,
    this.province,
    this.city,
    this.dateOfBirth,
    this.workType,
    this.gender,
    this.nationalIdNumber,
    this.vehicleType,
    this.plateNumber,
    this.vehicleColor,
    this.emergencyContactName,
    this.emergencyContactRelationship,
    this.emergencyContactPhone,
    this.documentUrls = const {},
  });

  final String status;
  final bool canResubmit;
  final bool submitted;
  final String? statusReason;
  final String? firstName;
  final String? lastName;
  final String? province;
  final String? city;
  final DateTime? dateOfBirth;
  final String? workType;
  final String? gender;
  final String? nationalIdNumber;
  final String? vehicleType;
  final String? plateNumber;
  final String? vehicleColor;
  final String? emergencyContactName;
  final String? emergencyContactRelationship;
  final String? emergencyContactPhone;
  final Map<String, String> documentUrls;

  factory DriverProfileDto.fromJson(Map<String, dynamic> json) {
    const documentFields = {
      'PROFILE_PHOTO': 'profilePhotoUrl',
      'NATIONAL_ID_FRONT': 'nationalIdFrontUrl',
      'NATIONAL_ID_BACK': 'nationalIdBackUrl',
      'LICENSE_FRONT': 'drivingLicenseFrontUrl',
      'LICENSE_BACK': 'drivingLicenseBackUrl',
      'VEHICLE_REGISTRATION': 'vehicleRegistrationUrl',
      'INSURANCE': 'insuranceUrl',
      'HEALTH_CERTIFICATE': 'healthCertificateUrl',
    };
    return DriverProfileDto(
      status: json['status'] as String,
      canResubmit: json['canResubmit'] as bool? ?? false,
      submitted: json['submitted'] as bool? ?? false,
      statusReason: json['statusReason'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      province: json['province'] as String?,
      city: json['city'] as String?,
      dateOfBirth: DateTime.tryParse(json['dateOfBirth'] as String? ?? ''),
      workType: json['workType'] as String?,
      gender: json['gender'] as String?,
      nationalIdNumber: json['nationalIdNumber'] as String?,
      vehicleType: json['vehicleType'] as String?,
      plateNumber: json['plateNumber'] as String?,
      vehicleColor: json['vehicleColor'] as String?,
      emergencyContactName: json['emergencyContactName'] as String?,
      emergencyContactRelationship: json['emergencyContactRelationship'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      documentUrls: {
        for (final entry in documentFields.entries)
          if (json[entry.value] != null) entry.key: json[entry.value] as String,
      },
    );
  }
}
