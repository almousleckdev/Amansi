package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
import com.amansi.promotions.domain.OfferWindow;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;

import java.util.Optional;
import java.util.UUID;
import java.util.function.Function;
import java.util.function.Supplier;

@Component
class PersonalCouponIssuer {

    static final UUID SYSTEM_ISSUER = new UUID(0, 0);
    private static final int CODE_ATTEMPTS = 10;

    private final CouponRepository coupons;
    private final PersonalCouponCodes codes = new PersonalCouponCodes();

    PersonalCouponIssuer(@Qualifier("adminCouponRepository") CouponRepository coupons) {
        this.coupons = coupons;
    }

    Coupon issue(
            String codePrefix, @Nullable UUID campaignId, @Nullable String description, DiscountTerms terms, OfferWindow window,
            Function<CouponDetails, Coupon> couponOf, Supplier<Optional<Coupon>> alreadyIssued) {
        for (int attempt = 0; attempt < CODE_ATTEMPTS; attempt++) {
            var coupon = couponOf.apply(new CouponDetails(
                codes.next(codePrefix), campaignId, description, terms, Funding.platform(), window, 1, 1, false));
            if (coupons.insert(coupon)) {
                return coupon;
            }
            var concurrent = alreadyIssued.get();
            if (concurrent.isPresent()) {
                return concurrent.get();
            }
        }
        throw new ConflictException("a coupon code could not be generated, please try again");
    }
}
