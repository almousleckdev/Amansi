package com.amansi.cartordering.application;

import com.amansi.sharedkernel.Money;

public record CheckoutDiscount(String source, String label, String target, Money amount) {
}
