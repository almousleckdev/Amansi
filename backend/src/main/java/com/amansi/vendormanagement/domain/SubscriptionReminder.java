package com.amansi.vendormanagement.domain;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionReminder(UUID businessId, Instant dueAt) {
}
