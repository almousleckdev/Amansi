package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderCancelledByCustomer(UUID businessId, String reference, String reason) {
}
