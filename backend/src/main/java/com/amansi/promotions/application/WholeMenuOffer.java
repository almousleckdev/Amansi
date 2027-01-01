package com.amansi.promotions.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record WholeMenuOffer(UUID businessId, UUID feastId, String kind, long value, @Nullable Long minimumOrder, Instant until) {
}
