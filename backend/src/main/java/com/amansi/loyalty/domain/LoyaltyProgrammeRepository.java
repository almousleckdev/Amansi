package com.amansi.loyalty.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface LoyaltyProgrammeRepository {

    Optional<LoyaltyProgramme> find();

    void save(LoyaltyProgramme programme, UUID staffAccountId, Instant now);

    LoyaltyFigures figures();

    boolean isPromised(UUID productId, Instant now);

    void replaceDish(UUID productId, GiftDish replacement, Instant now);
}
