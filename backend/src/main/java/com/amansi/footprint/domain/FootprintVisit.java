package com.amansi.footprint.domain;

import java.time.Instant;
import java.util.UUID;

public record FootprintVisit(UUID customerId, UUID businessId, Instant lastViewedAt) {
}
