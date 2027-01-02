package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableWaiterComing(UUID customerId, UUID visitId, String businessName) {
}
