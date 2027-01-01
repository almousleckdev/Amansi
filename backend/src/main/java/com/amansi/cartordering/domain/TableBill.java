package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.Map;

public record TableBill(List<TableOrder> orders) {

    private static final int MOST_WAITING_CASH_ORDERS = 3;

    public TableBill {
        orders = List.copyOf(orders);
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

    public void requireNothingInProgress() {
        if (orders.stream().anyMatch(order -> order.status() == TableOrderStatus.PENDING_PAYMENT)) {
            throw new ConflictException(
                "a payment is under way at this table", "TABLE_PAYMENT_IN_PROGRESS", Map.of());
        }
        if (orders.stream().anyMatch(order -> !order.status().isFinal())) {
            throw new ConflictException(
                "an order is still in progress at this table", "TABLE_ORDER_IN_PROGRESS", Map.of());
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

    private static Money totalOf(List<TableOrder> counted) {
        return counted.stream().map(TableOrder::total).reduce(Money.zero(CurrencyCode.XOF), Money::add);
    }
}
