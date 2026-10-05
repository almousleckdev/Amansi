package com.amansi.cartordering.domain;

public record OrderLabel(
    String reference, String businessName, long foodSales, long deliveryFee, long serviceFee, long total) {
}
