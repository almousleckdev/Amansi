package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

public final class Promotion {

    private final UUID id;
    private final PromotionOwner owner;
    private final @Nullable UUID businessId;
    private final UUID createdBy;
    private final Instant createdAt;
    private final OfferLifecycle lifecycle;
    private PromotionDetails details;
    private Instant updatedAt;

    private Promotion(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, OfferLifecycle lifecycle,
            PromotionDetails details, Instant updatedAt) {
        this.id = id;
        this.owner = owner;
        this.businessId = businessId;
        this.createdBy = createdBy;
        this.createdAt = createdAt;
        this.lifecycle = lifecycle;
        this.details = details;
        this.updatedAt = updatedAt;
    }

    public static Promotion create(
            PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, PromotionDetails details, Instant now) {
        requireAllowed(owner, businessId, details);
        return new Promotion(UUID.randomUUID(), owner, businessId, createdBy, now, OfferLifecycle.draft(), details, now);
    }

    public static Promotion restore(
            UUID id, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt, OfferLifecycle lifecycle,
            PromotionDetails details, Instant updatedAt) {
        return new Promotion(id, owner, businessId, createdBy, createdAt, lifecycle, details, updatedAt);
    }

    public static void requireAllowed(PromotionOwner owner, @Nullable UUID businessId, PromotionDetails details) {
        OfferRules.validate(owner, businessId, details.terms(), details.funding());
        requireScopeFits(owner, details.scope(), details.locationIds());
        if (owner == PromotionOwner.PLATFORM && !details.selection().isWholeMenu()) {
            throw new IllegalArgumentException("only a restaurant chooses dishes");
        }
    }

    public void revise(PromotionDetails changed, Instant now) {
        lifecycle.requireEditable();
        requireAllowed(owner, businessId, changed);
        details = changed;
        updatedAt = now;
    }

    public void submit(Instant now) {
        requireAllowed(owner, businessId, details);
        lifecycle.submit();
        updatedAt = now;
    }

    public void activate(UUID adminId, Instant now) {
        lifecycle.activate(adminId, now);
        updatedAt = now;
    }

    public void pause(PromotionOwner by, @Nullable String reason, Instant now) {
        PlatformPause.requireReason(owner, by, reason);
        lifecycle.pause(by, reason);
        updatedAt = now;
    }

    public void resume(PromotionOwner by, Instant now) {
        requireAllowed(owner, businessId, details);
        lifecycle.resume(by);
        updatedAt = now;
    }

    public void end(Instant now) {
        lifecycle.end();
        updatedAt = now;
    }

    public boolean appliesTo(UUID orderBusinessId, UUID orderLocationId) {
        return switch (details.scope()) {
            case PLATFORM_WIDE -> true;
            case BUSINESS -> orderBusinessId.equals(businessId);
            case LOCATIONS -> orderBusinessId.equals(businessId) && details.locationIds().contains(orderLocationId);
        };
    }

    public boolean runsAt(Instant moment, ZoneId zone) {
        var hours = details.hours();
        return details.window().contains(moment) && (hours == null || hours.includes(LocalDateTime.ofInstant(moment, zone)));
    }

    public boolean isForEveryDishAllDay() {
        return details.selection().isWholeMenu() && details.hours() == null;
    }

    public boolean hasUsesLeft(OfferUsage usage) {
        return usage.allowsAnother(details.perCustomerLimit(), details.totalUsageLimit()) && budgetLeft(usage) > 0;
    }

    public long budgetLeft(OfferUsage usage) {
        var budget = details.totalBudget();
        return budget == null ? Long.MAX_VALUE : Math.max(0, budget - usage.amountSpent());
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
        return details;
    }

    public DiscountTerms terms() {
        return details.terms();
    }

    public Funding funding() {
        return details.funding();
    }

    public PromotionAudience audience() {
        return details.audience();
    }

    public PromotionSelection selection() {
        return details.selection();
    }

    public String name() {
        return details.name();
    }

    public @Nullable Integer perCustomerLimit() {
        return details.perCustomerLimit();
    }

    public @Nullable Integer totalUsageLimit() {
        return details.totalUsageLimit();
    }

    public @Nullable Long totalBudget() {
        return details.totalBudget();
    }

    public int priority() {
        return details.priority();
    }
}
