package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.IdDocumentType;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record VendorApplicationView(
    BusinessStatus status,
    @Nullable String rejectionReason,
    boolean canResubmit,
    int resubmissionCount,
    String legalName,
    String displayName,
    String businessPhoneNumber,
    String businessEmail,
    BusinessType businessType,
    @Nullable UUID primaryCategoryId,
    List<UUID> additionalCategoryIds,
    @Nullable String certificateUrl,
    @Nullable String logoUrl,
    @Nullable String ownerFullName,
    @Nullable IdDocumentType ownerIdDocumentType,
    @Nullable String ownerIdFrontUrl,
    @Nullable String ownerIdBackUrl) {
}
