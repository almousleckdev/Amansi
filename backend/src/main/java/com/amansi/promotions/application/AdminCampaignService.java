package com.amansi.promotions.application;

import com.amansi.promotions.domain.CampaignOverview;
import com.amansi.promotions.domain.CampaignDetails;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CampaignView;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import java.util.function.BiConsumer;

@Service
public class AdminCampaignService {

    private static final String RESOURCE = "Campaign";

    private final CampaignRepository campaigns;
    private final FeastCalendarService feasts;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    public AdminCampaignService(@Qualifier("adminCampaignRepository") CampaignRepository campaigns, FeastCalendarService feasts, AdminActionAuditor auditor, Clock clock) {
        this.campaigns = campaigns;
        this.feasts = feasts;
        this.auditor = auditor;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public Page<CampaignView> search(CampaignFilter filter, PageRequest pageRequest) {
        return campaigns.search(filter, pageRequest);
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Campaign create(CampaignDetails details) {
        feasts.requireKnown(details.feastId());
        var adminId = auditor.requireAdminId();
        var campaign = Campaign.create(PromotionOwner.PLATFORM, null, adminId, details, clock.instant());
        campaigns.insert(campaign);
        auditor.record("CAMPAIGN_CREATED", RESOURCE, campaign.id().toString(), campaign.name());
        return campaign;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public CampaignOverview overview() {
        return campaigns.overview(clock.instant());
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Campaign change(UUID id, CampaignDetails details) {
        feasts.requireKnown(details.feastId());
        return act(id, "CAMPAIGN_CHANGED", (campaign, now) -> {
            if (campaign.owner() != PromotionOwner.PLATFORM) {
                throw new ResourceNotFoundException("campaign not found");
            }
            campaign.revise(details, now);
        });
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Campaign pause(UUID id) {
        return act(id, "CAMPAIGN_PAUSED", (campaign, now) -> campaign.pause(PromotionOwner.PLATFORM, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Campaign resume(UUID id) {
        return act(id, "CAMPAIGN_RESUMED", (campaign, now) -> campaign.resume(PromotionOwner.PLATFORM, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Campaign end(UUID id) {
        return act(id, "CAMPAIGN_ENDED", Campaign::end);
    }

    private Campaign act(UUID id, String action, BiConsumer<Campaign, Instant> transition) {
        var campaign = campaigns.findById(id).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
        transition.accept(campaign, clock.instant());
        if (!campaigns.update(campaign)) {
            throw new ConflictException("the campaign changed, please try again");
        }
        auditor.record(action, RESOURCE, id.toString(), campaign.name());
        return campaign;
    }
}
