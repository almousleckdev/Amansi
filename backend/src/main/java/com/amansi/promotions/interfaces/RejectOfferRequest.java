package com.amansi.promotions.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RejectOfferRequest(@NotBlank @Size(max = 500) String reason) {
}
