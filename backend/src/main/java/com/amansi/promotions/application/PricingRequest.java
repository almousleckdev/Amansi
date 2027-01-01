package com.amansi.promotions.application;

import com.amansi.promotions.domain.OrderedDish;
import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record PricingRequest(
    UUID customerId,
    boolean newCustomer,
    UUID businessId,
    UUID locationId,
    List<OrderedDish> dishes,
    long deliveryFee,
    long commission,
    List<String> couponCodes) {
}
