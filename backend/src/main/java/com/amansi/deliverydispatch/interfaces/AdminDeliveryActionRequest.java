package com.amansi.deliverydispatch.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record AdminDeliveryActionRequest(@NotBlank @Size(max = 500) String reason) {
}
