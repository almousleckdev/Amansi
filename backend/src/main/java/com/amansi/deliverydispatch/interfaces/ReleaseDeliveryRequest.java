package com.amansi.deliverydispatch.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ReleaseDeliveryRequest(@NotBlank @Size(max = 200) String reason) {
}
