package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

public record SubscriptionPayment(
    UUID id,
    UUID businessId,
    int months,
    long amountMinorUnits,
    String currency,
    Instant periodStart,
    Instant periodEnd,
    Instant paidAt,
    String reference,
    @Nullable UUID recordedBy) {

    private static final Pattern SPACES = Pattern.compile("\\s+");

    public String referenceKey() {
        return keyOf(reference);
    }

    public boolean hasReference(String other) {
        return referenceKey().equals(keyOf(other));
    }

    private static String keyOf(String reference) {
        return SPACES.matcher(reference).replaceAll("").toLowerCase(Locale.ROOT);
    }
}
