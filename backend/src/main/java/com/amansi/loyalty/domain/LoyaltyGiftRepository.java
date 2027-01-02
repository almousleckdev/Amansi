package com.amansi.loyalty.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface LoyaltyGiftRepository {

    List<CardOfCustomer> cardsOf(Collection<UUID> customerIds, Instant now);

    List<LoyaltyGift> readyOf(Collection<UUID> customerIds, Instant now);

    boolean useInOrder(UUID giftId, UUID orderId, Instant now);

    boolean giveAtTable(UUID giftId, UUID customerId, UUID visitId, UUID staffAccountId, Instant now);
}
