package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

public final class Coupon {

    private static final Pattern CODE = Pattern.compile("[A-Z0-9]{4,20}");

    private final UUID id;
    private final CouponSource source;
    private final PromotionOwner owner;
    private final @Nullable UUID businessId;
    private final UUID createdBy;
    private final @Nullable UUID holderCustomerId;
    private final @Nullable UUID referralId;
    private final Instant createdAt;
    private final OfferLifecycle lifecycle;
    private String code;
    private @Nullable UUID campaignId;
    private @Nullable String description;
    private DiscountTerms terms;
    private Funding funding;
    private OfferWindow window;
    private @Nullable Integer usageLimitTotal;
    private @Nullable Integer usageLimitPerCustomer;
    private boolean listed;
    private Instant updatedAt;

    private Coupon(
            UUID id, CouponSource source, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy,
            @Nullable UUID holderCustomerId, @Nullable UUID referralId, Instant createdAt, OfferLifecycle lifecycle,
            CouponDetails details, Instant updatedAt) {
        this.id = id;
        this.source = source;
        this.owner = owner;
        this.businessId = businessId;
        this.createdBy = createdBy;
        this.holderCustomerId = holderCustomerId;
        this.referralId = referralId;
        this.createdAt = createdAt;
        this.lifecycle = lifecycle;
        this.updatedAt = updatedAt;
        apply(details);
    }

    public static Coupon create(
            CouponSource source, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, CouponDetails details, Instant now) {
        OfferRules.validate(owner, businessId, details.terms(), details.funding());
        return new Coupon(UUID.randomUUID(), source, owner, businessId, createdBy, null, null, now, OfferLifecycle.draft(), details, now);
    }

    public static Coupon issueForReferral(UUID holderCustomerId, UUID referralId, UUID issuedBy, CouponDetails details, Instant now) {
        return issueTo(holderCustomerId, CouponSource.REFERRAL, referralId, issuedBy, details, now);
    }

    public static Coupon issueAsGift(UUID holderCustomerId, UUID issuedBy, CouponDetails details, Instant now) {
        return issueTo(holderCustomerId, CouponSource.GIFT, null, issuedBy, details, now);
    }

    private static Coupon issueTo(
            UUID holderCustomerId, CouponSource source, @Nullable UUID referralId, UUID issuedBy, CouponDetails details, Instant now) {
        OfferRules.validate(PromotionOwner.PLATFORM, null, details.terms(), details.funding());
        var lifecycle = OfferLifecycle.draft();
        lifecycle.activate(issuedBy, now);
        return new Coupon(
            UUID.randomUUID(), source, PromotionOwner.PLATFORM, null, issuedBy, holderCustomerId, referralId, now, lifecycle,
            details, now);
    }

    public static Coupon restore(
            UUID id, CouponSource source, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy, Instant createdAt,
            OfferLifecycle lifecycle, CouponDetails details, Instant updatedAt) {
        return new Coupon(id, source, owner, businessId, createdBy, null, null, createdAt, lifecycle, details, updatedAt);
    }

    public static Coupon restoreHeld(
            UUID id, CouponSource source, PromotionOwner owner, @Nullable UUID businessId, UUID createdBy,
            @Nullable UUID holderCustomerId, @Nullable UUID referralId, Instant createdAt, OfferLifecycle lifecycle,
            CouponDetails details, Instant updatedAt) {
        return new Coupon(
            id, source, owner, businessId, createdBy, holderCustomerId, referralId, createdAt, lifecycle, details, updatedAt);
    }

    public static String normalise(String code) {
        var normalised = code.trim().toUpperCase(Locale.ROOT);
        if (!CODE.matcher(normalised).matches()) {
            throw new IllegalArgumentException("a code is 4 to 20 letters and digits");
        }
        return normalised;
    }

    public void revise(CouponDetails details, Instant now) {
        lifecycle.requireEditable();
        OfferRules.validate(owner, businessId, details.terms(), details.funding());
        apply(details);
        this.updatedAt = now;
    }

    public void submit(Instant now) {
        OfferRules.validate(owner, businessId, terms, funding);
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
        OfferRules.validate(owner, businessId, terms, funding);
        lifecycle.resume(by);
        updatedAt = now;
    }

    public void end(Instant now) {
        lifecycle.end();
        updatedAt = now;
    }

    private void apply(CouponDetails details) {
        this.code = normalise(details.code());
        this.campaignId = details.campaignId();
        this.description = details.description();
        this.terms = details.terms();
        this.funding = details.funding();
        this.window = details.window();
        this.usageLimitTotal = details.usageLimitTotal();
        this.usageLimitPerCustomer = details.usageLimitPerCustomer();
        this.listed = details.listed();
    }

    public UUID id() {
        return id;
    }

    public CouponSource source() {
        return source;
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

    public @Nullable UUID holderCustomerId() {
        return holderCustomerId;
    }

    public @Nullable UUID referralId() {
        return referralId;
    }

    public boolean isPersonal() {
        return holderCustomerId != null;
    }

    public boolean isHeldBy(UUID customerId) {
        return holderCustomerId == null || holderCustomerId.equals(customerId);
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

    public String code() {
        return code;
    }

    public CouponDetails details() {
        return new CouponDetails(code, campaignId, description, terms, funding, window, usageLimitTotal, usageLimitPerCustomer, listed);
    }

    public DiscountTerms terms() {
        return terms;
    }

    public Funding funding() {
        return funding;
    }

    public OfferWindow window() {
        return window;
    }

    public @Nullable Integer usageLimitTotal() {
        return usageLimitTotal;
    }

    public boolean listed() {
        return listed;
    }

    public @Nullable Integer usageLimitPerCustomer() {
        return usageLimitPerCustomer;
    }
}
