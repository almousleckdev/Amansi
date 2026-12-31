package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.ApprovalPolicy;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.PromotionView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;
import java.util.function.BiConsumer;

@Service
public class AdminPromotionService {

    private static final String RESOURCE = "Promotion";

    private final PromotionRepository promotions;
    private final CampaignRepository campaigns;
    private final AdminActionAuditor auditor;
    private final ApprovalPolicy approvalPolicy;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public AdminPromotionService(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions,
            @Qualifier("adminCampaignRepository") CampaignRepository campaigns, AdminActionAuditor auditor,
            ApprovalPolicy approvalPolicy,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events, Clock clock) {
        this.promotions = promotions;
        this.campaigns = campaigns;
        this.auditor = auditor;
        this.approvalPolicy = approvalPolicy;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public Page<PromotionView> search(OfferFilter filter, PageRequest pageRequest) {
        return promotions.search(filter, pageRequest);
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion create(PromotionDetails details) {
        requirePlatformCampaign(details);
        var promotion = Promotion.create(PromotionOwner.PLATFORM, null, adminId(), details, clock.instant());
        promotions.insert(promotion);
        auditor.record("PROMOTION_CREATED", RESOURCE, promotion.id().toString(), promotion.name());
        return promotion;
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion update(UUID id, PromotionDetails details) {
        var promotion = load(id);
        if (promotion.owner() != PromotionOwner.PLATFORM) {
            throw new DomainException("a restaurant's offer can only be approved, refused or paused, not edited", "VENDOR_OFFER_READ_ONLY");
        }
        requirePlatformCampaign(details);
        promotion.revise(details, clock.instant());
        save(promotion);
        auditor.record("PROMOTION_UPDATED", RESOURCE, id.toString(), promotion.name());
        return promotion;
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion activate(UUID id) {
        return act(id, "PROMOTION_ACTIVATED", null, (promotion, now) -> {
            if (promotion.owner() != PromotionOwner.PLATFORM) {
                throw new DomainException("only Naddina's own offers are activated here", "VENDOR_OFFER_READ_ONLY");
            }
            promotion.activate(adminId(), now);
        });
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion pause(UUID id) {
        return act(id, "PROMOTION_PAUSED", null, (promotion, now) -> promotion.pause(PromotionOwner.PLATFORM, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion resume(UUID id) {
        return act(id, "PROMOTION_RESUMED", null, (promotion, now) -> promotion.resume(PromotionOwner.PLATFORM, approvalPolicy, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Promotion end(UUID id) {
        return act(id, "PROMOTION_ENDED", null, (promotion, now) -> promotion.end(now));
    }

    @RequiresPermission(Permission.PROMOTION_APPROVE)
    public Promotion approve(UUID id) {
        return review(id, "PROMOTION_APPROVED", null, (promotion, now) -> promotion.approve(adminId(), now));
    }

    @RequiresPermission(Permission.PROMOTION_APPROVE)
    public Promotion reject(UUID id, String reason) {
        return review(id, "PROMOTION_REJECTED", reason, (promotion, now) -> promotion.reject(reason, now));
    }

    private Promotion review(UUID id, String action, @Nullable String reason, BiConsumer<Promotion, java.time.Instant> transition) {
        return transaction.execute(status -> {
            var promotion = act(id, action, reason, transition);
            if (promotion.businessId() != null) {
                events.publishEvent(new VendorOfferReviewed(
                    promotion.businessId(), VendorOfferKind.PROMOTION, promotion.name(), reason == null, reason));
            }
            return promotion;
        });
    }

    private Promotion act(UUID id, String action, @Nullable String detail, BiConsumer<Promotion, java.time.Instant> transition) {
        var promotion = load(id);
        transition.accept(promotion, clock.instant());
        save(promotion);
        auditor.record(action, RESOURCE, id.toString(), detail == null ? promotion.name() : detail);
        return promotion;
    }

    private Promotion load(UUID id) {
        return promotions.findById(id).orElseThrow(() -> new ResourceNotFoundException("promotion not found"));
    }

    private void save(Promotion promotion) {
        if (!promotions.update(promotion)) {
            throw new ConflictException("the promotion changed, please try again");
        }
    }

    private void requirePlatformCampaign(PromotionDetails details) {
        if (details.campaignId() == null) {
            return;
        }
        var campaign = campaigns.findById(details.campaignId()).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
        if (campaign.owner() != PromotionOwner.PLATFORM) {
            throw new DomainException("an offer from Naddina can only join a campaign from Naddina");
        }
    }

    private UUID adminId() {
        return auditor.currentAdminId().orElseThrow(() -> new IllegalStateException("no admin is signed in"));
    }

}
