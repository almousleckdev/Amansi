package com.amansi.cartordering.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record GuestVisits(UUID customerId, int deliveries, int tableVisits, Instant lastVisitAt) {

    public int total() {
        return deliveries + tableVisits;
    }
}
