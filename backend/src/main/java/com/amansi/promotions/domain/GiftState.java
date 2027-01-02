package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum GiftState {
    USED,
    DISH_NOT_ORDERED,
    NOT_ENOUGH_FOOD,
    BETTER_DISCOUNT
}
