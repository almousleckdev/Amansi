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
    @Nullable TableBillPaymentResponse openPayment, @Nullable Instant cashAskedAt,
    List<TablePersonResponse> people, List<TableWaitingPersonResponse> waiting, @Nullable TableCallResponse call) {

    static TableVisitResponse from(TableVisitView view, TableOrderWindows windows, UUID viewer) {
        var company = TableCompanyMapper.forFriends(view.company());
        var visit = view.visit();
        var closing = visit.closing();
        return new TableVisitResponse(
            visit.id(), visit.tableNumber(), visit.partySize(), visit.openedAt(), closing == null ? null : closing.closedAt(),
            TableRestaurantResponse.of(view),
            company.orders(view.bill().orders(), windows),
            CartPriceResponse.from(view.bill().dueInCash()), CartPriceResponse.from(view.bill().paid()),
            visit.isOpen() && view.bill().canBePaid(), TableBillPaymentResponse.from(view.openPayment(), windows, view.company(), viewer),
            visit.cashAskedAt(), company.people(visit, view.bill(), viewer), company.waiting(),
            TableCallResponse.from(view.company().company().call()));
    }
}
