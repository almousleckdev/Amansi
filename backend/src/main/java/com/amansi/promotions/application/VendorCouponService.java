package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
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
public class VendorCouponService {

    private final CouponRepository coupons;
    private final CampaignRepository campaigns;
    private final ApprovalPolicy approvalPolicy;
    private final Clock clock;

    public VendorCouponService(
            @Qualifier("tenantCouponRepository") CouponRepository coupons,
            @Qualifier("tenantCampaignRepository") CampaignRepository campaigns, ApprovalPolicy approvalPolicy, Clock clock) {
        this.coupons = coupons;
        this.campaigns = campaigns;
        this.approvalPolicy = approvalPolicy;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_READ)
    public Page<CouponView> search(OfferFilter filter, PageRequest pageRequest) {
        return coupons.search(filter, pageRequest);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon create(UUID staffId, CouponDetails details) {
        var businessId = VendorPromotionService.currentBusiness();
        checkCampaign(businessId, details);
        var coupon = Coupon.create(
            details.campaignId() == null ? CouponSource.MANUAL : CouponSource.CAMPAIGN, PromotionOwner.VENDOR, businessId, staffId,
            details, clock.instant());
        if (!coupons.insert(coupon)) {
            throw codeTaken();
        }
        return coupon;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon update(UUID id, CouponDetails details) {
        checkCampaign(VendorPromotionService.currentBusiness(), details);
        var coupon = load(id);
        coupon.revise(details, clock.instant());
        save(coupon);
        return coupon;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon submit(UUID id) {
        return act(id, (coupon, now) -> coupon.submit(approvalPolicy, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon pause(UUID id) {
        return act(id, (coupon, now) -> coupon.pause(PromotionOwner.VENDOR, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon resume(UUID id) {
        return act(id, (coupon, now) -> coupon.resume(PromotionOwner.VENDOR, approvalPolicy, now));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public Coupon end(UUID id) {
        return act(id, (coupon, now) -> coupon.end(now));
    }

    private Coupon act(UUID id, BiConsumer<Coupon, Instant> transition) {
        var coupon = load(id);
        transition.accept(coupon, clock.instant());
        save(coupon);
        return coupon;
    }

    private void checkCampaign(UUID businessId, CouponDetails details) {
        if (details.campaignId() == null) {
            return;
        }
        var campaign = campaigns.findById(details.campaignId()).orElseThrow(() -> new ResourceNotFoundException("campaign not found"));
        if (!businessId.equals(campaign.businessId())) {
            throw new ResourceNotFoundException("campaign not found");
        }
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
}
