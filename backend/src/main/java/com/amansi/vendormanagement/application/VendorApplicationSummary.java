package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.BusinessStatus;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record VendorApplicationSummary(
    UUID id, String legalName, String displayName, BusinessType businessType, BusinessStatus status,
    @Nullable String rejectionReason, @Nullable String statusReason, int resubmissionCount,
    boolean resubmissionAllowed, Instant submittedAt) {
}
