package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public record TableBillPayment(
    UUID id, UUID businessId, UUID visitId, UUID customerId, Money amount, Instant startedAt, Set<UUID> orderIds) {

    public TableBillPayment {
        orderIds = Set.copyOf(orderIds);
        if (orderIds.isEmpty() || amount.isZero()) {
            throw new IllegalArgumentException("a bill payment covers at least one order");
        }
    }

    public static TableBillPayment start(
            TableVisit visit, UUID payerId, TableBill bill, Money expected, Instant now) {
        visit.requireOpen();
        bill.requirePayable(expected);
        return new TableBillPayment(
            UUID.randomUUID(), visit.businessId(), visit.id(), payerId, bill.dueInCash(), now, dueOrders(bill));
    }

    public boolean covers(TableBill bill) {
        return orderIds.equals(dueOrders(bill));
    }

    public boolean overlaps(TableBill bill) {
        return dueOrders(bill).stream().anyMatch(orderIds::contains);
    }

    public Instant deadline(Duration window) {
        return startedAt.plus(window);
    }

    private static Set<UUID> dueOrders(TableBill bill) {
        return bill.ordersDueInCash().stream().map(TableOrder::id).collect(Collectors.toSet());
    }
}
