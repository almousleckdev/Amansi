package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverApplicationReviewServiceApplicant(
    LocalDate dateOfBirth, @Nullable String workType, @Nullable String gender) {
}
