package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record DriverSubmissionState(boolean submitted, @Nullable Instant submittedAt) {

    public static DriverSubmissionState notSubmitted() {
        return new DriverSubmissionState(false, null);
    }

    public DriverSubmissionState submit(Instant now) {
        if (submitted) {
            throw new DomainException("driver profile has already been submitted");
        }
        return new DriverSubmissionState(true, now);
    }
}
