package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverProfileView;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverProfileResponse(
    String status,
    @Nullable String statusReason,
    boolean canResubmit,
    int resubmissionCount,
    boolean submitted,
    @Nullable String firstName,
    @Nullable String lastName,
    @Nullable String province,
    @Nullable String city,
    @Nullable LocalDate dateOfBirth,
    @Nullable String workType,
    @Nullable String gender,
    @Nullable String nationalIdNumber,
    @Nullable String vehicleType,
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

    public static DriverProfileResponse from(DriverProfileView view) {
        return new DriverProfileResponse(
            view.status().name(), view.statusReason(), view.canResubmit(), view.resubmissionCount(), view.submitted(),
            view.firstName(), view.lastName(), view.province(), view.city(), view.dateOfBirth(),
            view.workType() == null ? null : view.workType().name(), view.gender() == null ? null : view.gender().name(),
            view.nationalIdNumber(),
            view.vehicleType() == null ? null : view.vehicleType().name(), view.plateNumber(), view.vehicleColor(),
            view.profilePhotoUrl(), view.nationalIdFrontUrl(), view.nationalIdBackUrl(), view.drivingLicenseFrontUrl(),
            view.drivingLicenseBackUrl(), view.vehicleRegistrationUrl(), view.insuranceUrl(), view.healthCertificateUrl(), view.emergencyContactName(),
            view.emergencyContactRelationship(), view.emergencyContactPhone(), view.termsAccepted(),
            view.privacyAccepted(), view.codeOfConductAccepted(), view.goodStandingDeclared());
    }
}
