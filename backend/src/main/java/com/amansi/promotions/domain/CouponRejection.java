package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum CouponRejection {
    UNKNOWN_CODE,
    NOT_ACTIVE,
    NOT_YET_VALID,
    EXPIRED,
    MIN_ORDER_NOT_MET,
    USAGE_LIMIT_REACHED,
    NOT_FOR_THIS_RESTAURANT,
    CANNOT_COMBINE,
    NO_EFFECT
}
