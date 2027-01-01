package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

public record CashCollection(
    UUID id, UUID businessId, UUID visitId, Money amount, @Nullable Money tendered, UUID collectedBy, Instant collectedAt,
    UUID requestId, List<UUID> orderIds, @Nullable CashReversal reversal) {

    public CashCollection {
        orderIds = List.copyOf(orderIds);
        if (orderIds.isEmpty() || amount.isZero()) {
            throw new IllegalArgumentException("a collection covers at least one order");
        }
        if (tendered != null && tendered.amountMinorUnits() < amount.amountMinorUnits()) {
            throw new DomainException("the cash given is less than the amount due", "CASH_NOT_ENOUGH");
        }
    }

    public static CashCollection of(
            TableVisit visit, TableBill bill, Money expected, @Nullable Money tendered, UUID staffAccountId, UUID requestId,
            Instant now) {
        visit.requireOpen();
        var due = bill.dueInCash();
        if (due.isZero() || !due.equals(expected)) {
            throw new ConflictException(
                "the amount due changed", "CASH_DUE_CHANGED", Map.of("due", due.amountMinorUnits()));
        }
        return new CashCollection(
            UUID.randomUUID(), visit.businessId(), visit.id(), due, tendered, staffAccountId, now, requestId,
            bill.ordersDueInCash().stream().map(TableOrder::id).toList(), null);
    }

    public boolean isFor(Money requestedAmount, @Nullable Money requestedTendered) {
        return amount.equals(requestedAmount) && Objects.equals(tendered, requestedTendered);
    }

    public @Nullable Money change() {
        return tendered == null ? null : tendered.subtract(amount);
    }

    public CashCollection reversedBy(CashReversal given) {
        return new CashCollection(id, businessId, visitId, amount, tendered, collectedBy, collectedAt, requestId, orderIds, given);
    }

    public CashReversal reverse(TableVisit visit, String reason, UUID staffAccountId, Instant now) {
        visit.requireOpen();
        return new CashReversal(id, StatusReason.normalized(reason), staffAccountId, now);
    }
}
