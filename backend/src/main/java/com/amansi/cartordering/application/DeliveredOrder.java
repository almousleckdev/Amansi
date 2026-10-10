package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record DeliveredOrder(UUID orderId, long foodSubtotalMinorUnits, Instant deliveredAt) {
}
