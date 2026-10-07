package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record ReviewableOrder(UUID orderId, UUID businessId, UUID locationId) {
}
