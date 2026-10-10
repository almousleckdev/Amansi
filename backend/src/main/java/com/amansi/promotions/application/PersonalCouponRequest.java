package com.amansi.promotions.application;

import com.amansi.promotions.domain.DiscountKind;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record PersonalCouponRequest(
    UUID holderCustomerId,
    UUID referralId,
    String description,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    int validDays) {
}
