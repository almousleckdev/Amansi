package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.List;

@NamedInterface
public record PricedOrder(
    List<AppliedDiscount> discounts, List<LineDiscount> lineDiscounts, List<OfferLimit> limits, List<RejectedCode> rejectedCodes,
    long total, @Nullable GiftOnOrder gift) {

    public PricedOrder {
        discounts = List.copyOf(discounts);
        lineDiscounts = List.copyOf(lineDiscounts);
        limits = List.copyOf(limits);
        rejectedCodes = List.copyOf(rejectedCodes);
    }

    public PricedOrder(
            List<AppliedDiscount> discounts, List<LineDiscount> lineDiscounts, List<OfferLimit> limits,
            List<RejectedCode> rejectedCodes, long total) {
        this(discounts, lineDiscounts, limits, rejectedCodes, total, null);
    }

    PricedOrder with(GiftOnOrder offered) {
        return new PricedOrder(discounts, lineDiscounts, limits, rejectedCodes, total, offered);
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
