package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

public record SubscriptionFilter(@Nullable SubscriptionStatus status, @Nullable String businessName) {
}
