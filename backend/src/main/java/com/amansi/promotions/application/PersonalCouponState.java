package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum PersonalCouponState {
    AVAILABLE,
    USED,
    EXPIRED
}
