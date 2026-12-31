package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class Promotion {

    private final UUID id;
    private final PromotionOwner owner;
    private final @Nullable UUID businessId;
    private final UUID createdBy;
    private final Instant createdAt;
    private final OfferLifecycle lifecycle;
    private @Nullable UUID campaignId;
    private String name;
    private @Nullable String description;
    private PromotionScope scope;
    private List<UUID> locationIds;
    private PromotionAudience audience;
    private DiscountTerms terms;
    private Funding funding;
    private @Nullable Integer perCustomerLimit;
    private @Nullable Integer totalUsageLimit;
    private @Nullable Long totalBudget;
    private OfferWindow window;
    private int priority;
    private Instant updatedAt;

    private Promotion(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, OfferLifecycle lifecycle,
            @Nullable UUID campaignId, String name, @Nullable String description, PromotionScope scope, List<UUID> locationIds,
            PromotionAudience audience, DiscountTerms terms, Funding funding, @Nullable Integer perCustomerLimit,
            @Nullable Integer totalUsageLimit, @Nullable Long totalBudget, OfferWindow window, int priority, Instant updatedAt) {
        this.id = id;
        this.owner = owner;
        this.businessId = businessId;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
        this.lifecycle = lifecycle;
        this.campaignId = campaignId;
        this.name = name;
        this.description = description;
        this.scope = scope;
        this.locationIds = List.copyOf(locationIds);
        this.audience = audience;
        this.terms = terms;
        this.funding = funding;
        this.perCustomerLimit = perCustomerLimit;
        this.totalUsageLimit = totalUsageLimit;
        this.totalBudget = totalBudget;
        this.window = window;
        this.priority = priority;
        this.updatedAt = updatedAt;
    }

    public static Promotion create(
            PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, PromotionDetails details, Instant now) {
        OfferRules.validate(owner, businessId, details.terms(), details.funding());
        requireScopeFits(owner, details.scope(), details.locationIds());
        return new Promotion(
            UUID.randomUUID(), owner, businessId, createdBy, now, OfferLifecycle.draft(), details.campaignId(), details.name().trim(),
            details.description(), details.scope(), details.locationIds(), details.audience(), details.terms(), details.funding(),
            details.perCustomerLimit(), details.totalUsageLimit(), details.totalBudget(), details.window(), details.priority(), now);
    }

    public static Promotion restore(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, OfferLifecycle lifecycle,
            PromotionDetails details, Instant updatedAt) {
        return new Promotion(
            id, owner, businessId, createdBy, createdAt, lifecycle, details.campaignId(), details.name(), details.description(),
            details.scope(), details.locationIds(), details.audience(), details.terms(), details.funding(), details.perCustomerLimit(),
            details.totalUsageLimit(), details.totalBudget(), details.window(), details.priority(), updatedAt);
    }

    public void revise(PromotionDetails details, Instant now) {
        lifecycle.requireEditable();
        OfferRules.validate(owner, businessId, details.terms(), details.funding());
        requireScopeFits(owner, details.scope(), details.locationIds());
        if (owner == PromotionOwner.VENDOR && !details.equals(details())) {
            lifecycle.withdrawApproval();
        }
        this.campaignId = details.campaignId();
        this.name = details.name().trim();
        this.description = details.description();
        this.scope = details.scope();
        this.locationIds = List.copyOf(details.locationIds());
        this.audience = details.audience();
        this.terms = details.terms();
        this.funding = details.funding();
        this.perCustomerLimit = details.perCustomerLimit();
        this.totalUsageLimit = details.totalUsageLimit();
        this.totalBudget = details.totalBudget();
        this.window = details.window();
        this.priority = details.priority();
        this.updatedAt = now;
    }

    public void submit(ApprovalPolicy policy, Instant now) {
        lifecycle.submit(needsApproval(policy));
        updatedAt = now;
    }

    public void activate(UUID adminId, Instant now) {
        lifecycle.activate(adminId, now);
        updatedAt = now;
    }

    public void approve(UUID adminId, Instant now) {
        lifecycle.approve(adminId, now);
        updatedAt = now;
    }

    public void reject(String reason, Instant now) {
        lifecycle.reject(reason);
        updatedAt = now;
    }

    public void pause(PromotionOwner by, Instant now) {
        lifecycle.pause(by);
        updatedAt = now;
    }

    public void resume(PromotionOwner by, ApprovalPolicy policy, Instant now) {
        lifecycle.resume(by, needsApproval(policy));
        updatedAt = now;
    }

    public void end(Instant now) {
        lifecycle.end();
        updatedAt = now;
    }

    private boolean needsApproval(ApprovalPolicy policy) {
        return owner == PromotionOwner.VENDOR && policy.requiresApproval(terms, perCustomerLimit != null);
    }

    public boolean appliesTo(UUID orderBusinessId, UUID orderLocationId) {
        return switch (scope) {
            case PLATFORM_WIDE -> true;
            case BUSINESS -> orderBusinessId.equals(businessId);
            case LOCATIONS -> orderBusinessId.equals(businessId) && locationIds.contains(orderLocationId);
        };
    }

    private static void requireScopeFits(PromotionOwner owner, PromotionScope scope, List<UUID> locationIds) {
        if (owner == PromotionOwner.PLATFORM && scope != PromotionScope.PLATFORM_WIDE) {
            throw new IllegalArgumentException("an offer from Naddina applies to every restaurant");
        }
        if (owner == PromotionOwner.VENDOR && scope == PromotionScope.PLATFORM_WIDE) {
            throw new IllegalArgumentException("a restaurant cannot make an offer for every restaurant");
        }
        if ((scope == PromotionScope.LOCATIONS) == locationIds.isEmpty()) {
            throw new IllegalArgumentException("choose at least one location, and only when the offer is limited to locations");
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

    public Instant updatedAt() {
        return updatedAt;
    }

    public OfferLifecycle lifecycle() {
        return lifecycle;
    }

    public OfferStatus status() {
        return lifecycle.status();
    }

    public PromotionDetails details() {
        return new PromotionDetails(
            campaignId, name, description, scope, locationIds, audience, terms, funding, perCustomerLimit, totalUsageLimit,
            totalBudget, window, priority);
    }

    public DiscountTerms terms() {
        return terms;
    }

    public Funding funding() {
        return funding;
    }

    public PromotionAudience audience() {
        return audience;
    }

    public String name() {
        return name;
    }

    public @Nullable Integer perCustomerLimit() {
        return perCustomerLimit;
    }

    public @Nullable Integer totalUsageLimit() {
        return totalUsageLimit;
    }

    public @Nullable Long totalBudget() {
        return totalBudget;
    }

    public OfferWindow window() {
        return window;
    }

    public int priority() {
        return priority;
    }

    public List<UUID> locationIds() {
        return locationIds;
    }
}
