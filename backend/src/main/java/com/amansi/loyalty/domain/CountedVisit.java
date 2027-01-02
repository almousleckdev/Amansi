package com.amansi.loyalty.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record CountedVisit(
    VisitKind kind, UUID sourceId, UUID businessId, UUID customerId, UUID locationId, String businessName,
    long paidMinorUnits, Instant finishedAt) {
}
