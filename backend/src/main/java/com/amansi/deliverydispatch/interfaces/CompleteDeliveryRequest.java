package com.amansi.deliverydispatch.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CompleteDeliveryRequest(@NotBlank @Size(max = 10) String code) {
}
