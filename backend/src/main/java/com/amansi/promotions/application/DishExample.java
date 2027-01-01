package com.amansi.promotions.application;

public record DishExample(String dishName, long price, long discount) {

    public long priceAfterDiscount() {
        return price - discount;
    }
}
