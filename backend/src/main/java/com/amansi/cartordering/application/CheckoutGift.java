package com.amansi.cartordering.application;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record CheckoutGift(UUID productId, String dishName, String state, Money missingFood) {
}
