package com.amansi.promotions.domain;

public final class DishDiscount {

    private DishDiscount() {
    }

    public static long on(OrderedDish dish, DiscountTerms terms) {
        if (terms.isPercentage()) {
            return Math.min(terms.amountOn(dish.total()), RestaurantDiscountLimit.of(dish.total()));
        }
        return Math.min(terms.value(), RestaurantDiscountLimit.of(dish.unitPrice())) * dish.quantity();
    }
}
