package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CampaignView;
import com.amansi.promotions.domain.OfferWindow;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import java.util.function.BiConsumer;

@Service
public class VendorCampaignService {

    private final CampaignRepository campaigns;
    private final Clock clock;

    public VendorCampaignService(@Qualifier("tenantCampaignRepository") CampaignRepository campaigns, Clock clock) {
        this.campaigns = campaigns;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_READ)
    public Page<CampaignView> search(CampaignFilter filter, PageRequest pageRequest) {
        return campaigns.search(filter, pageRequest);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Campaign create(UUID staffId, String name, @Nullable String objective, @Nullable Long budget, OfferWindow window) {
        var campaign = Campaign.create(
            PromotionOwner.VENDOR, VendorPromotionService.currentBusiness(), staffId, name, objective, budget, window, clock.instant());
        campaigns.insert(campaign);
        return campaign;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Campaign pause(UUID id) {
        return act(id, (campaign, now) -> campaign.pause(PromotionOwner.VENDOR, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Campaign resume(UUID id) {
        return act(id, (campaign, now) -> campaign.resume(PromotionOwner.VENDOR, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Campaign end(UUID id) {
        return act(id, Campaign::end);
    }

    private Campaign act(UUID id, BiConsumer<Campaign, Instant> transition) {
        var campaign = campaigns.findById(id).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
        transition.accept(campaign, clock.instant());
        if (!campaigns.update(campaign)) {
            throw new ConflictException("the campaign changed, please try again");
        }
        return campaign;
    }
}
