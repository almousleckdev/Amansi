package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum DiscountKind {
    PERCENTAGE,
    FIXED,
    ONE_FREE,
    SET_PRICE
}
