package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record GiftOnOrder(UUID giftId, UUID productId, String dishName, GiftState state, long missingFood) {

    static GiftOnOrder of(OfferedDish dish, GiftState state) {
        return new GiftOnOrder(dish.giftId(), dish.productId(), dish.name(), state, 0);
    }

    static GiftOnOrder waitingFor(OfferedDish dish, long missingFood) {
        return new GiftOnOrder(dish.giftId(), dish.productId(), dish.name(), GiftState.NOT_ENOUGH_FOOD, missingFood);
    }

    public boolean isUsed() {
        return state == GiftState.USED;
    }
}
