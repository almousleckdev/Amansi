package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.promotions.application.CouponGiftService;
import com.amansi.promotions.application.CustomerCouponService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/coupons")
public class CustomerCouponController {

    private final CustomerCouponService coupons;
    private final CouponGiftService gifts;

    public CustomerCouponController(CustomerCouponService coupons, CouponGiftService gifts) {
        this.coupons = coupons;
        this.gifts = gifts;
    }

    @GetMapping
    public List<CustomerCouponResponse> mine() {
        return coupons.couponsOf(customerId()).stream().map(CustomerCouponResponse::from).toList();
    }

    @PostMapping("/gift")
    public ResponseEntity<CustomerCouponResponse> todaysGift() {
        return gifts.giveTodaysCoupon(customerId())
            .map(CustomerCouponResponse::from)
            .map(ResponseEntity::ok)
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    private static UUID customerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
