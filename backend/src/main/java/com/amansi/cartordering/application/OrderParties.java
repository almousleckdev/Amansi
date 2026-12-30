package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderParties(UUID businessId, UUID customerId, String reference) {
}
