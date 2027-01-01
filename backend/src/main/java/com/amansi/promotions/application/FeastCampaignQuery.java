package com.amansi.promotions.application;

import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@NamedInterface
@Service
public class FeastCampaignQuery {

    private final CampaignRepository campaigns;
    private final PromotionRepository promotions;
    private final Clock clock;

    public FeastCampaignQuery(
            @Qualifier("adminCampaignRepository") CampaignRepository campaigns,
            @Qualifier("adminPromotionRepository") PromotionRepository promotions, Clock clock) {
        this.campaigns = campaigns;
        this.promotions = promotions;
        this.clock = clock;
    }

    public List<LiveCampaign> live() {
        return campaigns.liveWithBanner(clock.instant()).stream()
            .map(campaign -> new LiveCampaign(
                campaign.id(), Objects.requireNonNull(campaign.details().headline()), Objects.requireNonNull(campaign.details().feastId()),
                campaign.details().window().until()))
            .toList();
    }

    public List<WholeMenuOffer> wholeMenuOffers(Map<UUID, UUID> locationOfBusiness) {
        var now = clock.instant();
        return promotions.liveOf(locationOfBusiness.keySet(), now).stream()
            .filter(promotion -> isAnnounced(promotion, now)
                && promotion.appliesTo(promotion.businessId(), locationOfBusiness.get(promotion.businessId())))
            .map(promotion -> new WholeMenuOffer(
                promotion.businessId(), promotion.details().feastId(), promotion.terms().kind().name(), promotion.terms().value(),
                promotion.terms().minimumOrder(), promotion.details().window().until()))
            .toList();
    }

    private static boolean isAnnounced(Promotion promotion, Instant now) {
        return promotion.selection().isWholeMenu() && promotion.details().feastId() != null
            && promotion.terms().target() == DiscountTarget.FOOD && promotion.audience() == PromotionAudience.EVERYONE
            && promotion.runsAt(now, BookingLocationQueryService.operatingZone());
    }
}
