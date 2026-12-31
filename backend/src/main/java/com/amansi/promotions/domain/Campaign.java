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
    private String name;
    private @Nullable String objective;
    private @Nullable Long budget;
    private OfferWindow window;
    private CampaignStatus status;
    private boolean pausedByPlatform;
    private Instant updatedAt;

    private Campaign(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, String name,
            @Nullable String objective, @Nullable Long budget, OfferWindow window, CampaignStatus status, boolean pausedByPlatform,
            Instant updatedAt) {
        if (name.isBlank() || name.trim().length() > 120) {
            throw new IllegalArgumentException("the name must be 1 to 120 characters");
        }
        if (objective != null && objective.length() > 500) {
            throw new IllegalArgumentException("the objective must be at most 500 characters");
        }
        if (budget != null && budget <= 0) {
            throw new IllegalArgumentException("the budget must be positive");
        }
        if (owner == PromotionOwner.VENDOR && businessId == null || owner == PromotionOwner.PLATFORM && businessId != null) {
            throw new IllegalArgumentException("a campaign belongs to its restaurant, or to Naddina alone");
        }
        this.id = id;
        this.owner = owner;
        this.businessId = businessId;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
        this.name = name.trim();
        this.objective = objective;
        this.budget = budget;
        this.window = window;
        this.status = status;
        this.pausedByPlatform = pausedByPlatform;
        this.updatedAt = updatedAt;
    }

    public static Campaign create(
            PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, String name, @Nullable String objective,
            @Nullable Long budget, OfferWindow window, Instant now) {
        return new Campaign(
            UUID.randomUUID(), owner, businessId, createdBy, now, name, objective, budget, window, CampaignStatus.ACTIVE, false, now);
    }

    public static Campaign restore(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, String name,
            @Nullable String objective, @Nullable Long budget, OfferWindow window, CampaignStatus status, boolean pausedByPlatform,
            Instant updatedAt) {
        return new Campaign(
            id, owner, businessId, createdBy, createdAt, name, objective, budget, window, status, pausedByPlatform, updatedAt);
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

    public String name() {
        return name;
    }

    public @Nullable String objective() {
        return objective;
    }

    public @Nullable Long budget() {
        return budget;
    }

    public OfferWindow window() {
        return window;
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
