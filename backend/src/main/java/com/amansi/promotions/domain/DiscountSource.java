package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum DiscountSource {
    PROMOTION,
    COUPON,
    LOYALTY
}
