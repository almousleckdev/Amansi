package com.amansi.deliverydispatch.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record DeliveryProgress(DeliveryMilestone milestone, @Nullable ArrivalWindow arrival) {
}
