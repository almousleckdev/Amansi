package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record TableOrder(
    UUID id, UUID visitId, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
    String locationName, @Nullable String businessLogoUrl, String reference, PaymentMethod payment, Money total,
    List<OrderLine> lines, Instant placedAt, @Nullable Instant paidAt, TableOrderProgress progress) {

    public TableOrder {
        lines = List.copyOf(lines);
    }

    public static TableOrder place(
            TableVisit visit, UUID customerId, TableOrderDraft draft, String reference, Instant now) {
        return new TableOrder(
            UUID.randomUUID(), visit.id(), customerId, visit.businessId(), visit.locationId(),
            visit.businessDisplayName(), visit.locationName(), draft.businessLogoUrl(), reference, draft.payment(),
            draft.total(), draft.lines(), now, null, TableOrderProgress.placed(draft.payment(), now));
    }

    public TableOrderStatus status() {
        return progress.status();
    }

    public boolean isPaid() {
        return paidAt != null;
    }

    public boolean isDueInCash() {
        return payment == PaymentMethod.CASH && paidAt == null && status().isAccepted();
    }

    public boolean isFor(PaymentMethod requestedPayment, Money requestedTotal) {
        return payment == requestedPayment && total.equals(requestedTotal);
    }

    public boolean isRefundable() {
        return payment == PaymentMethod.APP && paidAt != null && status().isRefusedOrCancelled();
    }

    public @Nullable Instant paymentDeadline(Duration window) {
        return status() == TableOrderStatus.PENDING_PAYMENT ? placedAt.plus(window) : null;
    }

    public @Nullable Instant answerDeadline(Duration window) {
        if (status() != TableOrderStatus.PLACED) {
            return null;
        }
        return (paidAt == null ? placedAt : paidAt).plus(window);
    }

    public TableOrder accept(Instant now) {
        return with(progress.accepted(now));
    }

    public TableOrder startPreparing(Instant now) {
        return with(progress.preparing(now));
    }

    public TableOrder serve(Instant now) {
        return with(progress.served(now));
    }

    public TableOrder reject(Instant now, String reason) {
        return with(progress.rejected(now, reason));
    }

    public TableOrder cancelByRestaurant(Instant now, String reason) {
        if (payment == PaymentMethod.CASH && paidAt != null) {
            throw new ConflictException(
                "the cash of this order was already received", "CASH_ALREADY_COLLECTED", Map.of());
        }
        return with(progress.cancelledByRestaurant(now, reason));
    }

    public TableOrder cancelByCustomer(Instant now) {
        return with(progress.cancelledByCustomer(now));
    }

    public TableOrder withLines(List<OrderLine> ordered) {
        return new TableOrder(
            id, visitId, customerId, businessId, locationId, businessDisplayName, locationName, businessLogoUrl,
            reference, payment, total, ordered, placedAt, paidAt, progress);
    }

    private TableOrder with(TableOrderProgress next) {
        return new TableOrder(
            id, visitId, customerId, businessId, locationId, businessDisplayName, locationName, businessLogoUrl,
            reference, payment, total, lines, placedAt, paidAt, next);
    }
}
