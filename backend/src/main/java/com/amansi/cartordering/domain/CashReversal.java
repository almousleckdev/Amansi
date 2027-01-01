package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record CashReversal(UUID collectionId, String reason, UUID reversedBy, Instant reversedAt) {
}
