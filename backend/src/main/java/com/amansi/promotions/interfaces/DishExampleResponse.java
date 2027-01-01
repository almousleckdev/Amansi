package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.DishExample;

public record DishExampleResponse(String dishName, long price, long discount, long customerPays, long restaurantReceives) {

    static DishExampleResponse from(DishExample example) {
        return new DishExampleResponse(
            example.dishName(), example.price(), example.discount(), example.priceAfterDiscount(), example.priceAfterDiscount());
    }
}
