package com.amansi.paymentscommission.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public interface WebhookEventRepository {

    boolean recordIfNew(String providerEventId, String eventType, Instant now);

    void recordOutcome(String providerEventId, @Nullable UUID paymentId, String outcome);
}
