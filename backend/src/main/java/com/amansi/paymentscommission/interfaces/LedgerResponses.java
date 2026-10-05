package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.LedgerLine;
import com.amansi.paymentscommission.domain.PaymentLedger.Totals;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Page;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class LedgerResponses {

    public static final String CURRENCY = CurrencyCode.XOF.name();

    private LedgerResponses() {
    }

    public record TotalsResponse(
        long collectedCount, long collectedAmount, long refundedCount, long refundedAmount, long refundsPending,
        long refundsFailed) {

        static TotalsResponse of(Totals totals) {
            return new TotalsResponse(
                totals.collectedCount(), totals.collectedAmount(), totals.refundedCount(), totals.refundedAmount(),
                totals.refundsPending(), totals.refundsFailed());
        }
    }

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

    public record VendorLedgerResponse(
        String currency, TotalsResponse totals, List<VendorTransaction> items, int page, int size, long total) {

        public static VendorLedgerResponse of(Page<LedgerLine> page, Totals totals) {
            return new VendorLedgerResponse(
                CURRENCY, TotalsResponse.of(totals), page.items().stream().map(VendorTransaction::of).toList(),
                page.page(), page.size(), page.total());
        }
    }

    public record AdminLedgerResponse(
        String currency, TotalsResponse totals, List<AdminTransaction> items, int page, int size, long total) {

        public static AdminLedgerResponse of(Page<LedgerLine> page, Totals totals) {
            return new AdminLedgerResponse(
                CURRENCY, TotalsResponse.of(totals), page.items().stream().map(AdminTransaction::of).toList(),
                page.page(), page.size(), page.total());
        }
    }
}
