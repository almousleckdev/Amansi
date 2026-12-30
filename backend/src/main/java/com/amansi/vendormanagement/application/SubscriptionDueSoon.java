package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record SubscriptionDueSoon(UUID businessId, Instant dueAt) {
}
