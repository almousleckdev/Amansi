package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Business;

import java.util.UUID;

public record BusinessRegistrationResponse(UUID businessId, String status) {

    public static BusinessRegistrationResponse from(Business business) {
        return new BusinessRegistrationResponse(business.id().value(), business.status().name());
    }
}
