package com.amansi.customeridentity.domain;

public record PhoneVerificationRequiredResult(String verificationToken) implements OAuthAuthenticationResult {
}
