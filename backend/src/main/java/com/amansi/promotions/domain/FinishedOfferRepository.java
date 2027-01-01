package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.UUID;

public interface FinishedOfferRepository {

    boolean exists(OfferKind kind, UUID id);

    boolean removeFromList(OfferKind kind, UUID id, Instant now);
}
