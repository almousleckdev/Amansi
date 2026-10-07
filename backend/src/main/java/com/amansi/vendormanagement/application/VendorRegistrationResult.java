package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.vendormanagement.domain.Business;

public record VendorRegistrationResult(Business business, TokenPair tokenPair) {
}
