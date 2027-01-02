package com.amansi.catalog.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DishWithdrawalRequested(UUID businessId, UUID productId) {
}
