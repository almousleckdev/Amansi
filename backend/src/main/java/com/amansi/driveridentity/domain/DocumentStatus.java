package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public enum DocumentStatus {
    MISSING,
    NO_EXPIRY_SET,
    VALID,
    EXPIRING_SOON,
    EXPIRED;

    public static final int EXPIRING_SOON_DAYS = 30;

    public static DocumentStatus of(boolean uploaded, @Nullable LocalDate expiresOn, LocalDate today) {
        if (!uploaded) {
            return MISSING;
        }
        if (expiresOn == null) {
            return NO_EXPIRY_SET;
        }
        if (expiresOn.isBefore(today)) {
            return EXPIRED;
        }
        return ChronoUnit.DAYS.between(today, expiresOn) <= EXPIRING_SOON_DAYS ? EXPIRING_SOON : VALID;
    }
}
