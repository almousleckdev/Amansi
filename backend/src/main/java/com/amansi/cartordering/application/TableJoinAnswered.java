package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableJoinAnswered(
    UUID customerId, UUID visitId, UUID requestId, String businessName, int tableNumber, boolean welcome) {
}
