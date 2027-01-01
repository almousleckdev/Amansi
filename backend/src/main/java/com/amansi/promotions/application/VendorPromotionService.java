package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.LocationOwnership;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.PromotionView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.function.BiConsumer;

@Service
public class VendorPromotionService {

    private final PromotionRepository promotions;
    private final CampaignRepository campaigns;
    private final LocationOwnership locations;
    private final RestaurantDishes dishes;
    private final FeastCalendarService feasts;
    private final Clock clock;

    public VendorPromotionService(
            @Qualifier("tenantPromotionRepository") PromotionRepository promotions,
            @Qualifier("tenantCampaignRepository") CampaignRepository campaigns, LocationOwnership locations,
            RestaurantDishes dishes, FeastCalendarService feasts, Clock clock) {
        this.promotions = promotions;
        this.campaigns = campaigns;
        this.locations = locations;
        this.dishes = dishes;
        this.feasts = feasts;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_READ)
    public Page<PromotionView> search(OfferFilter filter, PageRequest pageRequest) {
        return promotions.search(filter, pageRequest);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion create(UUID staffId, PromotionDetails details) {
        var businessId = currentBusiness();
        check(businessId, details);
        var promotion = Promotion.create(PromotionOwner.VENDOR, businessId, staffId, details, clock.instant());
        promotions.insert(promotion);
        return promotion;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion update(UUID id, PromotionDetails details, boolean choosesDishes) {
        var businessId = currentBusiness();
        check(businessId, details);
        var promotion = load(id);
        if (!choosesDishes && !promotion.isForEveryDishAllDay()) {
            throw new ConflictException(
                "this promotion is for chosen dishes or hours, change it in the restaurant app", "PROMOTION_NEEDS_APP", Map.of());
        }
        promotion.revise(details, clock.instant());
        save(promotion);
        return promotion;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion submit(UUID id) {
        return publish(id, Promotion::submit);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion pause(UUID id) {
        return act(id, (promotion, now) -> promotion.pause(PromotionOwner.VENDOR, null, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion resume(UUID id) {
        return publish(id, (promotion, now) -> promotion.resume(PromotionOwner.VENDOR, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Promotion end(UUID id) {
        return act(id, (promotion, now) -> promotion.end(now));
    }

    private Promotion publish(UUID id, BiConsumer<Promotion, Instant> transition) {
        return act(id, (promotion, now) -> {
            transition.accept(promotion, now);
            dishes.requirePublishable(currentBusiness(), promotion.details());
        });
    }

    private Promotion act(UUID id, BiConsumer<Promotion, Instant> transition) {
        var promotion = load(id);
        transition.accept(promotion, clock.instant());
        save(promotion);
        return promotion;
    }

    private void check(UUID businessId, PromotionDetails details) {
        if (!locations.allBelongTo(businessId, details.locationIds())) {
            throw new DomainException("one of the locations does not belong to your restaurant");
        }
        dishes.requireOwn(businessId, details.selection());
        feasts.requireKnown(details.feastId());
        if (details.campaignId() != null) {
            var campaign = campaigns.findById(details.campaignId()).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
            if (!businessId.equals(campaign.businessId())) {
                throw new ResourceNotFoundException("campaign not found");
            }
        }
    }

    private Promotion load(UUID id) {
        return promotions.findById(id).orElseThrow(() -> new ResourceNotFoundException("promotion not found"));
    }

    private void save(Promotion promotion) {
        if (!promotions.update(promotion)) {
            throw new ConflictException("the promotion changed, please try again");
        }
    }

    static UUID currentBusiness() {
        return TenantContext.current().map(TenantId::value).orElseThrow(MissingTenantContextException::new);
    }
}
