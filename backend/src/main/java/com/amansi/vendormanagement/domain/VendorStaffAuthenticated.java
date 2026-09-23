package com.amansi.vendormanagement.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record VendorStaffAuthenticated(TokenPair tokenPair) implements VendorStaffAuthenticationResult {
}
