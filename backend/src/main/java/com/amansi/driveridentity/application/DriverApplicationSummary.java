package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountStatus;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record DriverApplicationSummary(
    UUID id, String phoneNumber, @Nullable String fullName, @Nullable String city, @Nullable String province,
    DriverAccountStatus status, @Nullable String statusReason, boolean submitted,
    @Nullable Instant submittedAt, int resubmissionCount, boolean resubmissionAllowed,
    Instant createdAt) {
}
