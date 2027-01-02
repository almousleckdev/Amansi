package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

public record TableBill(List<TableOrder> orders) {

    private static final int MOST_WAITING_CASH_ORDERS = 3;

    public TableBill {
        orders = List.copyOf(orders);
    }

    public TableBill orderedBy(UUID customerId) {
        return new TableBill(orders.stream().filter(order -> order.customerId().equals(customerId)).toList());
    }

    public boolean hasReachedTheRestaurant() {
        return orders.stream().anyMatch(TableBill::isWithTheRestaurant);
    }

    public Set<UUID> servedCustomers() {
        return orders.stream().filter(order -> order.status() == TableOrderStatus.SERVED)
            .map(TableOrder::customerId).collect(Collectors.toUnmodifiableSet());
    }

    public Map<UUID, Long> paidByCustomer() {
        return servedCustomers().stream()
            .collect(Collectors.toUnmodifiableMap(
                Function.identity(), customerId -> orderedBy(customerId).paid().amountMinorUnits()));
    }

    public int dishes() {
        return orders.stream().filter(TableBill::isWithTheRestaurant)
            .flatMap(order -> order.lines().stream()).mapToInt(OrderLine::quantity).sum();
    }

    public List<TableOrder> ordersDueInCash() {
        return orders.stream().filter(TableOrder::isDueInCash).toList();
    }

    public Money dueInCash() {
        return totalOf(ordersDueInCash());
    }

    public Money paid() {
        return totalOf(orders.stream()
            .filter(order -> order.isPaid() && !order.status().isRefusedOrCancelled()).toList());
    }

    public boolean canBePaid() {
        return !dueInCash().isZero() && orders.stream().noneMatch(TableBill::isBeingPrepared);
    }

    public void requirePayable(Money expected) {
        requireServedAndDue();
        var due = dueInCash();
        if (!due.equals(expected)) {
            throw new ConflictException(
                "the total has changed", "TOTAL_CHANGED",
                Map.of("total", due.amountMinorUnits(), "currency", due.currency().name()));
        }
    }

    public void requireServedAndDue() {
        if (orders.stream().anyMatch(TableBill::isBeingPrepared)) {
            throw orderInProgress();
        }
        if (dueInCash().isZero()) {
            throw new ConflictException("nothing is due at this table", "TABLE_NOTHING_DUE", Map.of());
        }
    }

    public void requireNothingLeft() {
        requireNothingInProgress();
        requireNothingDue();
    }

    public void requireNothingDue() {
        var due = dueInCash();
        if (!due.isZero()) {
            throw new ConflictException(
                "cash is still due at this table", "TABLE_CASH_DUE", Map.of("due", due.amountMinorUnits()));
        }
    }

    public void requireNothingInProgress() {
        if (orders.stream().anyMatch(order -> order.status() == TableOrderStatus.PENDING_PAYMENT)) {
            throw new ConflictException(
                "a payment is under way at this table", "TABLE_PAYMENT_IN_PROGRESS", Map.of());
        }
        if (orders.stream().anyMatch(order -> !order.status().isFinal())) {
            throw orderInProgress();
        }
    }

    public void requireRoomFor(PaymentMethod payment) {
        var waiting = orders.stream()
            .filter(order -> order.payment() == PaymentMethod.CASH && order.status() == TableOrderStatus.PLACED).count();
        if (payment == PaymentMethod.CASH && waiting >= MOST_WAITING_CASH_ORDERS) {
            throw new ConflictException(
                "the restaurant has not answered the previous orders yet", "TABLE_TOO_MANY_WAITING", Map.of());
        }
    }

    private static boolean isWithTheRestaurant(TableOrder order) {
        return order.status() != TableOrderStatus.PENDING_PAYMENT && !order.status().isRefusedOrCancelled();
    }

    private static boolean isBeingPrepared(TableOrder order) {
        return order.status() == TableOrderStatus.ACCEPTED || order.status() == TableOrderStatus.PREPARING;
    }

    private static ConflictException orderInProgress() {
        return new ConflictException(
            "an order is still in progress at this table", "TABLE_ORDER_IN_PROGRESS", Map.of());
    }

    private static Money totalOf(List<TableOrder> counted) {
        return counted.stream().map(TableOrder::total).reduce(Money.zero(CurrencyCode.XOF), Money::add);
    }
}
