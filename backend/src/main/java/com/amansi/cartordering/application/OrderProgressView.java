package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderProgressView(UUID customerId, String businessName, OrderProgressPhase phase) {
}
