package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record DriverApplicationDetail(
    DriverApplicationSummary summary, @Nullable DriverApplicationReviewServiceApplicant applicant,
    @Nullable DriverApplicationReviewServiceVehicle vehicle, @Nullable DriverApplicationReviewServiceDocuments documents,
    @Nullable EmergencyContact emergencyContact, @Nullable DriverApplicationReviewServiceConsents consents) {
}
