package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record OfferUsage(long totalUses, long customerUses, long amountSpent) {

    public static final OfferUsage NONE = new OfferUsage(0, 0, 0);

    boolean allowsAnother(@Nullable Integer perCustomerLimit, @Nullable Integer totalLimit) {
        return (perCustomerLimit == null || customerUses < perCustomerLimit) && (totalLimit == null || totalUses < totalLimit);
    }
}
