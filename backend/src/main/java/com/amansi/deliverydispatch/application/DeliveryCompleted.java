package com.amansi.deliverydispatch.application;

import com.amansi.sharedkernel.Money;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record DeliveryCompleted(
    UUID deliveryTaskId, UUID driverId, String orderReference, Money earning, Instant completedAt) {
}
