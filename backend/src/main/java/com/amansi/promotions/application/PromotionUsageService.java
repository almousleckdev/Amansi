package com.amansi.promotions.application;

import com.amansi.loyalty.application.LoyaltyGiftService;
import com.amansi.platform.api.ConflictException;
import com.amansi.promotions.domain.DiscountSource;
import com.amansi.promotions.domain.OfferLimit;
import com.amansi.promotions.domain.OfferUsage;
import com.amansi.promotions.domain.PricedOrder;
import com.amansi.promotions.domain.PromotedOrder;
import com.amansi.promotions.domain.UsageRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@NamedInterface
@Service
public class PromotionUsageService {

    private final UsageRepository usage;
    private final LoyaltyGiftService gifts;
    private final Clock clock;

    public PromotionUsageService(UsageRepository usage, LoyaltyGiftService gifts, Clock clock) {
        this.usage = usage;
        this.gifts = gifts;
        this.clock = clock;
    }

    @Transactional
    public void reserve(UUID orderId, UUID customerId, PricedOrder priced, PromotedOrder order) {
        if (priced.discounts().isEmpty()) {
            return;
        }
        usage.lockOffers(priced.limits().stream().map(OfferLimit::offerId).toList());
        var promotionUsage = usage.promotionUsage(idsOf(priced.limits(), DiscountSource.PROMOTION), customerId);
        var couponUsage = usage.couponUsage(idsOf(priced.limits(), DiscountSource.COUPON), customerId);
        for (var limit : priced.limits()) {
            var current = (limit.source() == DiscountSource.PROMOTION ? promotionUsage : couponUsage).getOrDefault(limit.offerId(), OfferUsage.NONE);
            if (exceeded(limit, current)) {
                throw new ConflictException(
                    "a discount on this order is no longer available", "OFFER_NO_LONGER_AVAILABLE", Map.of("offerId", limit.offerId().toString()));
            }
        }
        usage.reserve(
            orderId, customerId,
            priced.discounts().stream().filter(discount -> discount.source() != DiscountSource.LOYALTY).toList(), order,
            clock.instant());
        var gift = priced.gift();
        if (gift != null && gift.isUsed()) {
            gifts.useInOrder(gift.giftId(), orderId);
        }
    }

    @Transactional
    public void consume(UUID orderId) {
        usage.consume(orderId, clock.instant());
    }

    @Transactional
    public void release(UUID orderId) {
        usage.release(orderId, clock.instant());
        gifts.freeFromOrder(orderId);
    }

    private static boolean exceeded(OfferLimit limit, OfferUsage current) {
        return limit.perCustomer() != null && current.customerUses() >= limit.perCustomer()
            || limit.total() != null && current.totalUses() >= limit.total()
            || limit.budget() != null && current.amountSpent() + limit.amount() > limit.budget();
    }

    private static List<UUID> idsOf(List<OfferLimit> limits, DiscountSource source) {
        return limits.stream().filter(limit -> limit.source() == source).map(OfferLimit::offerId).toList();
    }
}
