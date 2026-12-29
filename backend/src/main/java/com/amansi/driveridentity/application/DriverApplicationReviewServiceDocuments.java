package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record DriverApplicationReviewServiceDocuments(
    @Nullable String nationalIdNumber, @Nullable String profilePhotoUrl, @Nullable String nationalIdFrontUrl,
    @Nullable String nationalIdBackUrl, @Nullable String drivingLicenseFrontUrl,
    @Nullable String drivingLicenseBackUrl, @Nullable String vehicleRegistrationUrl,
    @Nullable String commercialPermitUrl, @Nullable String insuranceUrl,
    @Nullable String healthCertificateUrl) {
}
