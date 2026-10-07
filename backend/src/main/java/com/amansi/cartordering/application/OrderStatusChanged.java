package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderStatus;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderStatusChanged(
    UUID customerId, String reference, String businessName, OrderStatus status, @Nullable String reason) {
}
