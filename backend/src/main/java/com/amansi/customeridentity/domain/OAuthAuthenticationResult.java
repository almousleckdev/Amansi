package com.amansi.customeridentity.domain;

public sealed interface OAuthAuthenticationResult permits AuthenticatedResult, PhoneVerificationRequiredResult {
}
