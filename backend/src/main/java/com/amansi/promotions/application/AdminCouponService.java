package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.ApprovalPolicy;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.CouponSource;
import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.function.BiConsumer;

@Service
public class AdminCouponService {

    private static final String RESOURCE = "Coupon";

    private final CouponRepository coupons;
    private final CampaignRepository campaigns;
    private final AdminActionAuditor auditor;
    private final ApprovalPolicy approvalPolicy;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public AdminCouponService(
            @Qualifier("adminCouponRepository") CouponRepository coupons,
            @Qualifier("adminCampaignRepository") CampaignRepository campaigns, AdminActionAuditor auditor,
            ApprovalPolicy approvalPolicy,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events, Clock clock) {
        this.coupons = coupons;
        this.campaigns = campaigns;
        this.auditor = auditor;
        this.approvalPolicy = approvalPolicy;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public Page<CouponView> search(OfferFilter filter, PageRequest pageRequest) {
        return coupons.search(filter, pageRequest);
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon create(CouponDetails details) {
        requirePlatformCampaign(details);
        var coupon = Coupon.create(
            details.campaignId() == null ? CouponSource.MANUAL : CouponSource.CAMPAIGN, PromotionOwner.PLATFORM, null, adminId(),
            details, clock.instant());
        if (!coupons.insert(coupon)) {
            throw codeTaken();
        }
        auditor.record("COUPON_CREATED", RESOURCE, coupon.id().toString(), coupon.code());
        return coupon;
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon update(UUID id, CouponDetails details) {
        var coupon = load(id);
        if (coupon.owner() != PromotionOwner.PLATFORM) {
            throw new DomainException("a restaurant's coupon can only be approved, refused or paused, not edited", "VENDOR_OFFER_READ_ONLY");
        }
        requirePlatformCampaign(details);
        coupon.revise(details, clock.instant());
        save(coupon);
        auditor.record("COUPON_UPDATED", RESOURCE, id.toString(), coupon.code());
        return coupon;
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon activate(UUID id) {
        return act(id, "COUPON_ACTIVATED", null, (coupon, now) -> {
            if (coupon.owner() != PromotionOwner.PLATFORM) {
                throw new DomainException("only Naddina's own coupons are activated here", "VENDOR_OFFER_READ_ONLY");
            }
            coupon.activate(adminId(), now);
        });
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon pause(UUID id) {
        return act(id, "COUPON_PAUSED", null, (coupon, now) -> coupon.pause(PromotionOwner.PLATFORM, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon resume(UUID id) {
        return act(id, "COUPON_RESUMED", null, (coupon, now) -> coupon.resume(PromotionOwner.PLATFORM, approvalPolicy, now));
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Coupon end(UUID id) {
        return act(id, "COUPON_ENDED", null, (coupon, now) -> coupon.end(now));
    }

    @RequiresPermission(Permission.PROMOTION_APPROVE)
    public Coupon approve(UUID id) {
        return review(id, "COUPON_APPROVED", null, (coupon, now) -> coupon.approve(adminId(), now));
    }

    @RequiresPermission(Permission.PROMOTION_APPROVE)
    public Coupon reject(UUID id, String reason) {
        return review(id, "COUPON_REJECTED", reason, (coupon, now) -> coupon.reject(reason, now));
    }

    private Coupon review(UUID id, String action, @Nullable String reason, BiConsumer<Coupon, Instant> transition) {
        return transaction.execute(status -> {
            var coupon = act(id, action, reason, transition);
            if (coupon.businessId() != null) {
                events.publishEvent(new VendorOfferReviewed(
                    coupon.businessId(), VendorOfferKind.COUPON, coupon.code(), reason == null, reason));
            }
            return coupon;
        });
    }

    private Coupon act(UUID id, String action, @Nullable String detail, BiConsumer<Coupon, Instant> transition) {
        var coupon = load(id);
        transition.accept(coupon, clock.instant());
        save(coupon);
        auditor.record(action, RESOURCE, id.toString(), detail == null ? coupon.code() : detail);
        return coupon;
    }

    private Coupon load(UUID id) {
        return coupons.findById(id).orElseThrow(() -> new ResourceNotFoundException("coupon not found"));
    }

    private void save(Coupon coupon) {
        if (!coupons.update(coupon)) {
            throw codeTaken();
        }
    }

    private static ConflictException codeTaken() {
        return new ConflictException("this code is already used by another coupon", "COUPON_CODE_TAKEN", Map.of());
    }

    private void requirePlatformCampaign(CouponDetails details) {
        if (details.campaignId() == null) {
            return;
        }
        var campaign = campaigns.findById(details.campaignId()).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
        if (campaign.owner() != PromotionOwner.PLATFORM) {
            throw new DomainException("a coupon from Naddina can only join a campaign from Naddina");
        }
    }

    private UUID adminId() {
        return auditor.currentAdminId().orElseThrow(() -> new IllegalStateException("no admin is signed in"));
    }
}
