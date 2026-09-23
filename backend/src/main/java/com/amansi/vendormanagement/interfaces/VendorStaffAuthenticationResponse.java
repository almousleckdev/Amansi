package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.VendorStaffAuthenticated;
import com.amansi.vendormanagement.domain.VendorStaffAuthenticationResult;
import com.amansi.vendormanagement.domain.VendorStaffRegistrationPending;

import java.util.UUID;

public record VendorStaffAuthenticationResponse(
    boolean linkedToBusiness,
    String accessToken,
    String refreshToken,
    String onboardingToken,
    UUID staffAccountId) {

    public static VendorStaffAuthenticationResponse from(VendorStaffAuthenticationResult result) {
        return switch (result) {
            case VendorStaffAuthenticated authenticated -> new VendorStaffAuthenticationResponse(
                true, authenticated.tokenPair().accessToken(), authenticated.tokenPair().refreshToken(), null, null);
            case VendorStaffRegistrationPending pending -> new VendorStaffAuthenticationResponse(
                false, null, null, pending.onboardingToken(), pending.staffAccountId());
        };
    }
}
