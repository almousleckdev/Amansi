package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public record OrderFinanceSummary(
    String reference, String businessName, long foodSales, long deliveryFee, long serviceFee, long total) {
}
