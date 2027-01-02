package com.amansi.loyalty.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

public interface LoyaltyStampRepository {

    void lock(UUID customerId, UUID businessId);

    Optional<LoyaltyProgramme> programmeOf(UUID businessId);

    boolean isStamped(CountedVisit visit, LocalDate day);

    Optional<LoyaltyCard> openCardOf(UUID customerId, UUID businessId);

    void start(LoyaltyCard card, Instant now);

    void stamp(LoyaltyCard card, CountedVisit visit, LocalDate day);

    void complete(LoyaltyCard card, LoyaltyGift gift, Instant now);

    Optional<StampedCard> stampedBy(UUID sourceId);

    void takeBack(UUID stampId, Instant now);

    void moveLatestStamp(UUID fromCardId, UUID toCardId);

    boolean removeUnusedGift(UUID cardId);

    void reopen(UUID cardId);

    void remove(UUID cardId);
}
