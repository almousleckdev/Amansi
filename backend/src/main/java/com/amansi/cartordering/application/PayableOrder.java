package com.amansi.cartordering.application;

import com.amansi.sharedkernel.Money;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record PayableOrder(UUID orderId, UUID customerId, UUID businessId, Money total, boolean payable, boolean restaurantOpen) {
}
