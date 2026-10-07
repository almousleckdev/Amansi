package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OfferLimit(
    DiscountSource source, UUID offerId, @Nullable Long perCustomer, @Nullable Long total, @Nullable Long budget, long amount) {
}
