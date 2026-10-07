package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Business;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record BusinessProfileResponse(
    UUID id,
    String legalName,
    String displayName,
    @Nullable String description,
    String businessPhoneNumber,
    String businessEmail,
    String businessType,
    String status,
    @Nullable String logoUrl,
    @Nullable String coverImageUrl) {

    public static BusinessProfileResponse from(Business business) {
        return new BusinessProfileResponse(
            business.id().value(), business.legalName(), business.displayName(), business.description(),
            business.businessPhoneNumber().value(), business.businessEmail().value(), business.businessType().name(),
            business.status().name(), business.logoUrl(), business.coverImageUrl());
    }
}
