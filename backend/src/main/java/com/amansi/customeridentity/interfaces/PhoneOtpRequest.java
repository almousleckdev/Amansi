package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.Pattern;

public record PhoneOtpRequest(
    @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number") String phoneNumber
) {
}
