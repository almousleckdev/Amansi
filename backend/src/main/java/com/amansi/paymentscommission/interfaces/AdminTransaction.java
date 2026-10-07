package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.LedgerLine;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record AdminTransaction(
    UUID paymentId, UUID orderId, @Nullable String orderReference, @Nullable String businessName, String status,
    long amount, long restaurantShare, long deliveryFee, long serviceFee, String provider,
    String providerReference, Instant createdAt, @Nullable Instant capturedAt, @Nullable Instant refundedAt) {

    static AdminTransaction of(LedgerLine line) {
        var entry = line.entry();
        var order = line.order();
        return new AdminTransaction(
            entry.paymentId(), entry.orderId(), order == null ? null : order.reference(),
            order == null ? null : order.businessName(), entry.status().name(), entry.amount(),
            order == null ? 0 : order.foodSales(), order == null ? 0 : order.deliveryFee(),
            order == null ? 0 : order.serviceFee(), entry.provider(), entry.providerReference(),
            entry.createdAt(), entry.capturedAt(), entry.refundedAt());
    }
}
