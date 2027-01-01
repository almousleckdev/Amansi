package com.amansi.promotions.domain;

public final class DishDiscount {

    private DishDiscount() {
    }

    public static long on(OrderedDish dish, DiscountTerms terms) {
        return switch (terms.kind()) {
            case PERCENTAGE -> Math.min(terms.amountOn(dish.total()), RestaurantDiscountLimit.of(dish.total()));
            case FIXED -> Math.min(terms.value(), RestaurantDiscountLimit.of(dish.unitPrice())) * dish.quantity();
            case ONE_FREE, SET_PRICE -> 0;
        };
    }
}
