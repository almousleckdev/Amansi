package com.amansi.promotions.application;

import com.amansi.promotions.domain.OfferUsage;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.UsageRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@NamedInterface
@Service
public class RunningPromotionQuery {

    private final PromotionRepository promotions;
    private final UsageRepository usage;
    private final Clock clock;

    RunningPromotionQuery(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions, UsageRepository usage, Clock clock) {
        this.promotions = promotions;
        this.usage = usage;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<RunningPromotion> openTo(UUID customerId, Map<UUID, UUID> locationOfBusiness) {
        var now = clock.instant();
        var running = promotions.liveOf(locationOfBusiness.keySet(), now).stream()
            .filter(promotion -> promotion.audience() == PromotionAudience.EVERYONE
                && promotion.runsAt(now, BookingLocationQueryService.operatingZone())
                && promotion.appliesTo(promotion.businessId(), locationOfBusiness.get(promotion.businessId())))
            .toList();
        var used = usage.promotionUsage(running.stream().map(Promotion::id).toList(), customerId);
        return running.stream()
            .filter(promotion -> promotion.hasUsesLeft(used.getOrDefault(promotion.id(), OfferUsage.NONE)))
            .map(promotion -> new RunningPromotion(promotion.id(), promotion.businessId(), promotion.name()))
            .toList();
    }
}
