package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.List;

@NamedInterface
public record PricedOrder(
    List<AppliedDiscount> discounts, List<LineDiscount> lineDiscounts, List<OfferLimit> limits, List<RejectedCode> rejectedCodes,
    long total) {

    public PricedOrder {
        discounts = List.copyOf(discounts);
        lineDiscounts = List.copyOf(lineDiscounts);
        limits = List.copyOf(limits);
        rejectedCodes = List.copyOf(rejectedCodes);
    }

    public long discountOn(DiscountTarget target) {
        return discounts.stream().filter(discount -> discount.target() == target).mapToLong(AppliedDiscount::amount).sum();
    }

    public long totalDiscount() {
        return discounts.stream().mapToLong(AppliedDiscount::amount).sum();
    }

    public long platformFunded() {
        return discounts.stream().mapToLong(AppliedDiscount::platformFunded).sum();
    }

    public long vendorFunded() {
        return discounts.stream().mapToLong(AppliedDiscount::vendorFunded).sum();
    }
}
