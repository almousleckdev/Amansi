package com.amansi.deliverydispatch.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record DeliveryCodeLocked(
    UUID deliveryId,
    UUID orderId,
    String orderReference,
    UUID businessId,
    String vendorName,
    String vendorAddress,
    @Nullable String vendorPhone,
    UUID customerId,
    @Nullable String recipientName,
    @Nullable String recipientPhone,
    String dropoffAddress,
    UUID driverId,
    int failedAttempts,
    Instant lockedAt) {
}
