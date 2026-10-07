package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record AppliedDiscount(
    DiscountSource source,
    UUID sourceId,
    String label,
    DiscountTarget target,
    long amount,
    long platformFunded,
    long vendorFunded) {

    public AppliedDiscount {
        if (amount <= 0 || platformFunded < 0 || vendorFunded < 0 || amount != platformFunded + vendorFunded) {
            throw new IllegalArgumentException("a discount is positive and its funding adds up to it");
        }
    }
}
