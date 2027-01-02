package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.TableVisitView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record TableVisitResponse(
    UUID id, int tableNumber, int partySize, Instant openedAt, @Nullable Instant closedAt, TableRestaurantResponse restaurant,
    List<TableOrderResponse> orders, CartPriceResponse dueInCash, CartPriceResponse paid, boolean canPay,
    @Nullable TableBillPaymentResponse openPayment, @Nullable Instant cashAskedAt) {

    static TableVisitResponse from(TableVisitView view, TableOrderWindows windows) {
        var visit = view.visit();
        var closing = visit.closing();
        return new TableVisitResponse(
            visit.id(), visit.tableNumber(), visit.partySize(), visit.openedAt(), closing == null ? null : closing.closedAt(),
            TableRestaurantResponse.of(view),
            view.bill().orders().stream().map(order -> TableOrderResponse.from(order, windows)).toList(),
            CartPriceResponse.from(view.bill().dueInCash()), CartPriceResponse.from(view.bill().paid()),
            visit.isOpen() && view.bill().canBePaid(), TableBillPaymentResponse.from(view.openPayment(), windows),
            visit.cashAskedAt());
    }
}
