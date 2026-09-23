package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record OtpVerifyRequest(
    @NotBlank @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number")
    String phoneNumber,
    @NotBlank @Pattern(regexp = "^\\d{4}$", message = "must be a 4-digit code")
    String code
) {
}
