package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.VendorTableVisit;
import com.amansi.cartordering.domain.TableOrderStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record VendorTableVisitResponse(
    UUID id, UUID locationId, UUID tableId, int tableNumber, int partySize, Instant openedAt, @Nullable Instant closedAt,
    @Nullable String outcome, @Nullable String closeReason, long unpaidMinorUnits, @Nullable UUID closedBy,
    @Nullable VendorOrderCustomerResponse customer, List<TableOrderResponse> orders, CartPriceResponse dueInCash,
    CartPriceResponse paid, List<CashCollectionResponse> cash, @Nullable Instant cashAskedAt, boolean payingInApp,
    List<TablePersonResponse> people, List<TableWaitingPersonResponse> waiting, @Nullable TableCallResponse call,
    List<TableGiftResponse> gifts) {

    static VendorTableVisitResponse from(VendorTableVisit described, TableOrderWindows windows) {
        var visit = described.visit();
        var closing = visit.closing();
        var company = TableCompanyMapper.forTheRestaurant(described.company());
        return new VendorTableVisitResponse(
            visit.id(), visit.locationId(), visit.tableId(), visit.tableNumber(), visit.partySize(), visit.openedAt(),
            closing == null ? null : closing.closedAt(), closing == null ? null : closing.outcome().name(),
            closing == null ? null : closing.reason(), closing == null ? 0 : closing.unpaidMinorUnits(),
            closing == null ? null : closing.closedBy(), VendorOrderCustomerResponse.from(described.customer()),
            company.orders(
                described.bill().orders().stream().filter(order -> order.status() != TableOrderStatus.PENDING_PAYMENT).toList(), windows),
            CartPriceResponse.from(described.bill().dueInCash()), CartPriceResponse.from(described.bill().paid()),
            described.cash().stream().map(CashCollectionResponse::from).toList(), visit.cashAskedAt(),
            described.payingInApp(), company.people(visit, described.bill(), null), company.waiting(),
            TableCallResponse.from(described.company().company().call()),
            described.gifts().stream().map(TableGiftResponse::from).toList());
    }
}
