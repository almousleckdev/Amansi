package com.amansi.promotions.application;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.OfferWindow;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class PersonalCouponService {

    private static final String CODE_PREFIX = "RF";

    private final CouponRepository coupons;
    private final PersonalCouponIssuer issuer;
    private final Clock clock;

    public PersonalCouponService(@Qualifier("adminCouponRepository") CouponRepository coupons, PersonalCouponIssuer issuer, Clock clock) {
        this.coupons = coupons;
        this.issuer = issuer;
        this.clock = clock;
    }

    @Transactional
    public IssuedPersonalCoupon issue(PersonalCouponRequest request) {
        var existing = coupons.findOfReferral(request.referralId(), request.holderCustomerId());
        if (existing.isPresent()) {
            return issuedOf(existing.get());
        }
        var now = clock.instant();
        var terms = new DiscountTerms(
            DiscountTarget.FOOD, request.kind(), request.value(), request.maxDiscountMinorUnits(), request.minimumOrderMinorUnits());
        var window = new OfferWindow(now, now.plus(Duration.ofDays(request.validDays())));
        return issuedOf(issuer.issue(
            CODE_PREFIX, null, request.description(), terms, window,
            details -> Coupon.issueForReferral(
                request.holderCustomerId(), request.referralId(), PersonalCouponIssuer.SYSTEM_ISSUER, details, now),
            () -> coupons.findOfReferral(request.referralId(), request.holderCustomerId())));
    }

    @Transactional(readOnly = true)
    public List<PersonalCouponView> viewsOf(Collection<UUID> couponIds) {
        var now = clock.instant();
        return coupons.findViews(couponIds).stream().map(view -> PersonalCouponView.of(view, now)).toList();
    }

    private static IssuedPersonalCoupon issuedOf(Coupon coupon) {
        return new IssuedPersonalCoupon(coupon.id(), coupon.code(), coupon.window().until());
    }
}
