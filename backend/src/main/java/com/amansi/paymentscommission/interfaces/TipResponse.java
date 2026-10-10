package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.Tip;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TipResponse(
    UUID id,
    UUID orderId,
    String orderReference,
    String businessName,
    MoneyResponse amount,
    String status,
    @Nullable Instant capturedAt,
    Instant createdAt) {

    static TipResponse from(Tip tip) {
        return new TipResponse(
            tip.id(), tip.orderId(), tip.orderReference(), tip.businessName(), MoneyResponse.from(tip.amount()),
            tip.status().name(), tip.capturedAt(), tip.createdAt());
    }
}
