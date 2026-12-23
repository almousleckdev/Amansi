package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;

public record SampleBusinessSeed(
        String legalName,
        String displayName,
        String phoneNumber,
        String email,
        BusinessType businessType,
        String logoUrl,
        String coverImageUrl,
        String address,
        String city,
        String province,
        double latitude,
        double longitude,
        String primaryCuisineCategorySlug) {
}
