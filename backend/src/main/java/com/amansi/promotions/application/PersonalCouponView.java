package com.amansi.promotions.application;

import com.amansi.promotions.domain.DiscountKind;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record PersonalCouponView(
    UUID couponId,
    String code,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    Instant validUntil,
    PersonalCouponState state) {
}
