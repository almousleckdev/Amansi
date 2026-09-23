package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record DriverLegalConsents(
    @Nullable Instant acceptedTermsAt,
    @Nullable Instant acceptedPrivacyAt,
    @Nullable Instant acceptedCodeOfConductAt,
    boolean declaredGoodStanding) {

    public static DriverLegalConsents none() {
        return new DriverLegalConsents(null, null, null, false);
    }

    public DriverLegalConsents acceptTerms(Instant now) {
        return new DriverLegalConsents(now, acceptedPrivacyAt, acceptedCodeOfConductAt, declaredGoodStanding);
    }

    public DriverLegalConsents acceptPrivacy(Instant now) {
        return new DriverLegalConsents(acceptedTermsAt, now, acceptedCodeOfConductAt, declaredGoodStanding);
    }

    public DriverLegalConsents acceptCodeOfConduct(Instant now) {
        return new DriverLegalConsents(acceptedTermsAt, acceptedPrivacyAt, now, declaredGoodStanding);
    }

    public DriverLegalConsents declareGoodStanding() {
        return new DriverLegalConsents(acceptedTermsAt, acceptedPrivacyAt, acceptedCodeOfConductAt, true);
    }

    public boolean isComplete() {
        return acceptedTermsAt != null && acceptedPrivacyAt != null && acceptedCodeOfConductAt != null
            && declaredGoodStanding;
    }
}
