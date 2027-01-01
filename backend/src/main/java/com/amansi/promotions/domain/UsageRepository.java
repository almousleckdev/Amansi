package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public interface UsageRepository {

    Map<UUID, OfferUsage> promotionUsage(Collection<UUID> promotionIds, UUID customerId);

    Map<UUID, OfferUsage> couponUsage(Collection<UUID> couponIds, UUID customerId);

    void lockOffers(Collection<UUID> offerIds);

    void reserve(UUID orderId, UUID customerId, List<AppliedDiscount> discounts, PromotedOrder order, Instant now);

    int consume(UUID orderId, Instant now);

    int release(UUID orderId, Instant now);
}
