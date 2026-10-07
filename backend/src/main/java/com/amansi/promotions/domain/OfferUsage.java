package com.amansi.promotions.domain;

public record OfferUsage(long totalUses, long customerUses, long amountSpent) {

    public static final OfferUsage NONE = new OfferUsage(0, 0, 0);
}
