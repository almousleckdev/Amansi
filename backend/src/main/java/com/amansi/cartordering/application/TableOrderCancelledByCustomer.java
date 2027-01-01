package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableOrderCancelledByCustomer(UUID businessId, UUID orderId, UUID visitId, String reference, int tableNumber) {
}
