package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record PayoutAccountRequest(
    @NotBlank @Size(max = DriverPayoutAccount.MAX_REFERENCE_LENGTH) String accountReference,
    @NotBlank @Pattern(regexp = "\\d{4}") String verificationCode) {
}
