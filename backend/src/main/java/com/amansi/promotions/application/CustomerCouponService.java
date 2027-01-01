package com.amansi.promotions.application;

import com.amansi.promotions.domain.CouponGiftRepository;
import com.amansi.promotions.domain.CouponRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class CustomerCouponService {

    private static final int MOST_COUPONS = 100;

    private final CouponRepository coupons;
    private final CouponGiftRepository gifts;
    private final Clock clock;

    public CustomerCouponService(
            @Qualifier("adminCouponRepository") CouponRepository coupons, CouponGiftRepository gifts, Clock clock) {
        this.coupons = coupons;
        this.gifts = gifts;
        this.clock = clock;
    }

    public List<CustomerCoupon> couponsOf(UUID customerId) {
        var now = clock.instant();
        var origins = gifts.originsOfGiftsTo(customerId);
        return coupons.findHeldBy(customerId, MOST_COUPONS).stream()
            .map(view -> new CustomerCoupon(PersonalCouponView.of(view, now), origins.get(view.coupon().id())))
            .sorted(Comparator.comparing((CustomerCoupon held) -> held.coupon().state())
                .thenComparing(CustomerCouponService::endingSoonestFirstWhileUsable))
            .toList();
    }

    private static int endingSoonestFirstWhileUsable(CustomerCoupon first, CustomerCoupon second) {
        var order = first.coupon().validUntil().compareTo(second.coupon().validUntil());
        return first.coupon().state() == PersonalCouponState.AVAILABLE ? order : -order;
    }
}
