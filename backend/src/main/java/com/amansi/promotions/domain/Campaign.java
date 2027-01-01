package com.amansi.promotions.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public final class Campaign {

    private final UUID id;
    private final PromotionOwner owner;
    private final @Nullable UUID businessId;
    private final UUID createdBy;
    private final Instant createdAt;
    private CampaignDetails details;
    private CampaignStatus status;
    private boolean pausedByPlatform;
    private Instant updatedAt;

    private Campaign(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, CampaignDetails details,
            CampaignStatus status, boolean pausedByPlatform, Instant updatedAt) {
        if (owner == PromotionOwner.VENDOR && businessId == null || owner == PromotionOwner.PLATFORM && businessId != null) {
            throw new IllegalArgumentException("a campaign belongs to its restaurant, or to Naddina alone");
        }
        requireAllowed(owner, details);
        this.id = id;
        this.owner = owner;
        this.businessId = businessId;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
        this.details = details;
        this.status = status;
        this.pausedByPlatform = pausedByPlatform;
        this.updatedAt = updatedAt;
    }

    public static Campaign create(
            PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, CampaignDetails details, Instant now) {
        return new Campaign(UUID.randomUUID(), owner, businessId, createdBy, now, details, CampaignStatus.ACTIVE, false, now);
    }

    public static Campaign restore(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, CampaignDetails details,
            CampaignStatus status, boolean pausedByPlatform, Instant updatedAt) {
        return new Campaign(id, owner, businessId, createdBy, createdAt, details, status, pausedByPlatform, updatedAt);
    }

    public void revise(CampaignDetails changed, Instant now) {
        if (status == CampaignStatus.ENDED) {
            throw new ConflictException("a campaign that ended cannot be changed", "CAMPAIGN_STATE_INVALID", Map.of());
        }
        requireAllowed(owner, changed);
        details = changed;
        updatedAt = now;
    }

    private static void requireAllowed(PromotionOwner owner, CampaignDetails details) {
        if (owner == PromotionOwner.VENDOR && details.hasBanner()) {
            throw new IllegalArgumentException("only Naddina has a banner");
        }
        if (owner == PromotionOwner.VENDOR && details.givesCoupon()) {
            throw new IllegalArgumentException("only Naddina gives coupons to its customers");
        }
    }

    public void pause(PromotionOwner by, Instant now) {
        require(CampaignStatus.ACTIVE, "paused");
        status = CampaignStatus.PAUSED;
        pausedByPlatform = by == PromotionOwner.PLATFORM;
        updatedAt = now;
    }

    public void resume(PromotionOwner by, Instant now) {
        require(CampaignStatus.PAUSED, "resumed");
        PlatformPause.requireMayResume(pausedByPlatform, by);
        status = CampaignStatus.ACTIVE;
        pausedByPlatform = false;
        updatedAt = now;
    }

    public void end(Instant now) {
        if (status == CampaignStatus.ENDED) {
            throw new ConflictException("this campaign already ended", "CAMPAIGN_STATE_INVALID", Map.of());
        }
        status = CampaignStatus.ENDED;
        pausedByPlatform = false;
        updatedAt = now;
    }

    private void require(CampaignStatus expected, String action) {
        if (status != expected) {
            throw new ConflictException(
                "a campaign that is " + status.name().toLowerCase() + " cannot be " + action, "CAMPAIGN_STATE_INVALID", Map.of());
        }
    }

    public UUID id() {
        return id;
    }

    public PromotionOwner owner() {
        return owner;
    }

    public @Nullable UUID businessId() {
        return businessId;
    }

    public UUID createdBy() {
        return createdBy;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public CampaignDetails details() {
        return details;
    }

    public String name() {
        return details.name();
    }

    public CampaignStatus status() {
        return status;
    }

    public boolean isPausedByPlatform() {
        return pausedByPlatform;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
