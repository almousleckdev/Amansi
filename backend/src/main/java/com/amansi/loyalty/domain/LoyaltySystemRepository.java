package com.amansi.loyalty.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface LoyaltySystemRepository {

    Optional<LoyaltyGift> firstReadyOf(UUID customerId, UUID businessId, Instant now);

    void giveBack(UUID orderId);

    List<LoyaltyGift> claimReminders(Instant now);

    int removeAbandonedCards(Instant now);

    void eraseCustomer(UUID customerId);

    void eraseBusiness(UUID businessId);
}
