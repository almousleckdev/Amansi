package com.amansi.driveridentity.application;

import java.time.Instant;
import org.jspecify.annotations.Nullable;

public record DriverApplicationReviewServiceConsents(
    @Nullable Instant acceptedTermsAt, @Nullable Instant acceptedPrivacyAt,
    @Nullable Instant acceptedCodeOfConductAt, boolean declaredGoodStanding) {
}
