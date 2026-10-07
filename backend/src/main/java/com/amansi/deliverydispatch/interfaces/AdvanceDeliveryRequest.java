package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import jakarta.validation.constraints.NotNull;

public record AdvanceDeliveryRequest(@NotNull DeliveryStatus expectedStatus) {
}
