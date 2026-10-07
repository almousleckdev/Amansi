package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.VendorApplicationView;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record VendorApplicationResponse(
    String status,
    @Nullable String rejectionReason,
    boolean canResubmit,
    int resubmissionCount,
    String legalName,
    String displayName,
    String businessPhoneNumber,
    String businessEmail,
    String businessType,
    @Nullable UUID primaryCategoryId,
    List<UUID> additionalCategoryIds,
    @Nullable String certificateUrl,
    @Nullable String logoUrl,
    @Nullable String ownerFullName,
    @Nullable String ownerIdDocumentType,
    @Nullable String ownerIdFrontUrl,
    @Nullable String ownerIdBackUrl) {

    public static VendorApplicationResponse from(VendorApplicationView view) {
        return new VendorApplicationResponse(
            view.status().name(), view.rejectionReason(), view.canResubmit(), view.resubmissionCount(),
            view.legalName(), view.displayName(), view.businessPhoneNumber(), view.businessEmail(),
            view.businessType().name(), view.primaryCategoryId(), view.additionalCategoryIds(), view.certificateUrl(),
            view.logoUrl(), view.ownerFullName(),
            view.ownerIdDocumentType() == null ? null : view.ownerIdDocumentType().name(), view.ownerIdFrontUrl(),
            view.ownerIdBackUrl());
    }
}
