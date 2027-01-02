package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record TableVisit(
    UUID id, UUID businessId, UUID locationId, UUID tableId, int tableNumber, UUID customerId,
    String businessDisplayName, String locationName, int partySize, Instant openedAt, @Nullable Instant cashAskedAt,
    @Nullable VisitClosing closing) {

    public static final int LARGEST_PARTY = 20;

    public TableVisit {
        if (partySize < 1 || partySize > LARGEST_PARTY) {
            throw new IllegalArgumentException("a table is for 1 to " + LARGEST_PARTY + " people");
        }
    }

    public boolean isOpen() {
        return closing == null;
    }

    public TableVisit free(TableBill bill, UUID staffAccountId, Instant now) {
        requireOpen();
        bill.requireNothingInProgress();
        if (!bill.dueInCash().isZero()) {
            throw new ConflictException(
                "cash is still due at this table", "TABLE_CASH_DUE",
                Map.of("due", bill.dueInCash().amountMinorUnits()));
        }
        var outcome = bill.paid().isZero() ? TableVisitOutcome.NOTHING_ORDERED : TableVisitOutcome.SETTLED;
        return closedWith(new VisitClosing(now, outcome, 0, null, staffAccountId));
    }

    public TableVisit closeUnpaid(TableBill bill, String reason, UUID staffAccountId, Instant now) {
        requireOpen();
        bill.requireNothingInProgress();
        var due = bill.dueInCash();
        if (due.isZero()) {
            throw new ConflictException("nothing is due at this table", "TABLE_NOTHING_DUE", Map.of());
        }
        return closedWith(new VisitClosing(
            now, TableVisitOutcome.LEFT_UNPAID, due.amountMinorUnits(), StatusReason.normalized(reason), staffAccountId));
    }

    public void requireOpen() {
        if (!isOpen()) {
            throw new ConflictException("this table visit has ended", "TABLE_VISIT_CLOSED", Map.of());
        }
    }

    private TableVisit closedWith(VisitClosing end) {
        return new TableVisit(
            id, businessId, locationId, tableId, tableNumber, customerId, businessDisplayName, locationName, partySize,
            openedAt, cashAskedAt, end);
    }
}
