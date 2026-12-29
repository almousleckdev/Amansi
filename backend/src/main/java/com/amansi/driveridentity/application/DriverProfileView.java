package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.Gender;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.driveridentity.domain.WorkType;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverProfileView(
    DriverAccountStatus status,
    @Nullable String statusReason,
    boolean canResubmit,
    int resubmissionCount,
    boolean submitted,
    @Nullable String firstName,
    @Nullable String lastName,
    @Nullable String province,
    @Nullable String city,
    @Nullable LocalDate dateOfBirth,
    @Nullable WorkType workType,
    @Nullable Gender gender,
    @Nullable String nationalIdNumber,
    @Nullable VehicleType vehicleType,
    @Nullable String plateNumber,
    @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl,
    @Nullable String nationalIdFrontUrl,
    @Nullable String nationalIdBackUrl,
    @Nullable String drivingLicenseFrontUrl,
    @Nullable String drivingLicenseBackUrl,
    @Nullable String vehicleRegistrationUrl,
    @Nullable String insuranceUrl,
    @Nullable String healthCertificateUrl,
    @Nullable String emergencyContactName,
    @Nullable String emergencyContactRelationship,
    @Nullable String emergencyContactPhone,
    boolean termsAccepted,
    boolean privacyAccepted,
    boolean codeOfConductAccepted,
    boolean goodStandingDeclared) {
}
