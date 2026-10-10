package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DispatchFailed(UUID deliveryId, UUID orderId, String orderReference, UUID businessId, String vendorName) {
}
