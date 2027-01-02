package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableCashAsked(UUID businessId, UUID visitId, int tableNumber) {
}
