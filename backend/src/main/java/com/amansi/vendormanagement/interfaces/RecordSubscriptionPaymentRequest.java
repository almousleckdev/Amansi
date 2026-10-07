package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RecordSubscriptionPaymentRequest(
    @Min(1) @Max(12) int months, @NotBlank @Size(max = 120) String reference) {
}
