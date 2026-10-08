package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DeliveryCodeUnlocked(UUID driverId, String orderReference) {
}
