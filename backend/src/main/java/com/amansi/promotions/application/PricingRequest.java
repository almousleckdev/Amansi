package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record PricingRequest(
    UUID customerId,
    boolean newCustomer,
    UUID businessId,
    UUID locationId,
    long foodSubtotal,
    long deliveryFee,
    long commission,
    List<String> couponCodes) {
}
