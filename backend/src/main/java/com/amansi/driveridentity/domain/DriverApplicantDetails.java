package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverApplicantDetails(LocalDate dateOfBirth, @Nullable WorkType workType, @Nullable Gender gender) {

    public static final int MINIMUM_AGE = 18;
    public static final String UNDER_AGE_CODE = "DRIVER_UNDER_AGE";

    public DriverApplicantDetails {
        if (dateOfBirth == null) {
            throw new IllegalArgumentException("date of birth must not be null");
        }
    }

    public void requireAdultOn(LocalDate today) {
        if (dateOfBirth.isAfter(today.minusYears(MINIMUM_AGE))) {
            throw new DomainException("a driver must be at least " + MINIMUM_AGE + " years old", UNDER_AGE_CODE);
        }
    }
}
