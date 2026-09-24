package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.VendorRegistrationService.VendorRegistrationResult;

import java.util.UUID;

public record BusinessRegistrationResponse(UUID businessId, String status, String accessToken, String refreshToken) {

    public static BusinessRegistrationResponse from(VendorRegistrationResult result) {
        return new BusinessRegistrationResponse(
            result.business().id().value(), result.business().status().name(),
            result.tokenPair().accessToken(), result.tokenPair().refreshToken());
    }
}
