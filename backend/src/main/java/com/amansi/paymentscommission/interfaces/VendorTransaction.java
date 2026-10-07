package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.LedgerLine;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record VendorTransaction(
    UUID paymentId, UUID orderId, @Nullable String orderReference, String status, long charged,
    long restaurantShare, long deliveryFee, long serviceFee, Instant createdAt, @Nullable Instant capturedAt,
    @Nullable Instant refundedAt) {

    static VendorTransaction of(LedgerLine line) {
        var entry = line.entry();
        var order = line.order();
        return new VendorTransaction(
            entry.paymentId(), entry.orderId(), order == null ? null : order.reference(), entry.status().name(),
            entry.amount(), order == null ? 0 : order.foodSales(), order == null ? 0 : order.deliveryFee(),
            order == null ? 0 : order.serviceFee(), entry.createdAt(), entry.capturedAt(), entry.refundedAt());
    }
}
