package com.amansi.promotions.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public interface CouponGiftRepository {

    void lockBudget();

    boolean hasGiftOn(UUID customerId, LocalDate day);

    boolean hasWelcome(UUID customerId);

    boolean hasReturnSince(UUID customerId, Instant moment);

    Set<UUID> campaignsGivenTo(UUID customerId);

    GiftUsage usageIn(BudgetMonth month, Instant now);

    long committedToCampaign(UUID campaignId, Instant now);

    void insert(CouponGift gift);

    Map<UUID, GiftOrigin> originsOfGiftsTo(UUID customerId);
}
