package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum DiscountTarget {
    FOOD,
    DELIVERY_FEE,
    SERVICE_FEE
}
