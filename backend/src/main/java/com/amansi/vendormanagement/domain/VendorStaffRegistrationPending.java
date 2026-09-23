package com.amansi.vendormanagement.domain;

import java.util.UUID;

public record VendorStaffRegistrationPending(String onboardingToken, UUID staffAccountId) implements VendorStaffAuthenticationResult {
}
