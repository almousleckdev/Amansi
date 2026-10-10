package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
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

    static final UUID SYSTEM_ISSUER = new UUID(0, 0);
    private static final int CODE_ATTEMPTS = 10;

    private final CouponRepository coupons;
    private final PersonalCouponCodes codes = new PersonalCouponCodes();
    private final Clock clock;

    public PersonalCouponService(@Qualifier("adminCouponRepository") CouponRepository coupons, Clock clock) {
        this.coupons = coupons;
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
        for (int attempt = 0; attempt < CODE_ATTEMPTS; attempt++) {
            var details = new CouponDetails(codes.next(), null, request.description(), terms, Funding.platform(), window, 1, 1, false);
            var coupon = Coupon.issueForReferral(request.holderCustomerId(), request.referralId(), SYSTEM_ISSUER, details, now);
            if (coupons.insert(coupon)) {
                return issuedOf(coupon);
            }
            var concurrent = coupons.findOfReferral(request.referralId(), request.holderCustomerId());
            if (concurrent.isPresent()) {
                return issuedOf(concurrent.get());
            }
        }
        throw new ConflictException("a coupon code could not be generated, please try again");
    }

    @Transactional(readOnly = true)
    public List<PersonalCouponView> viewsOf(Collection<UUID> couponIds) {
        var now = clock.instant();
        return coupons.findViews(couponIds).stream().map(view -> viewOf(view, now)).toList();
    }

    private static IssuedPersonalCoupon issuedOf(Coupon coupon) {
        return new IssuedPersonalCoupon(coupon.id(), coupon.code(), coupon.window().until());
    }

    private static PersonalCouponView viewOf(CouponView view, java.time.Instant now) {
        var coupon = view.coupon();
        var terms = coupon.terms();
        var state = view.uses() > 0
            ? PersonalCouponState.USED
            : coupon.window().contains(now) ? PersonalCouponState.AVAILABLE : PersonalCouponState.EXPIRED;
        return new PersonalCouponView(
            coupon.id(), coupon.code(), terms.kind(), terms.value(), terms.maxDiscount(), terms.minimumOrder(),
            coupon.window().until(), state);
    }
}
