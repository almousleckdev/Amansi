package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;

import java.util.List;
import java.util.function.Function;
import java.util.stream.Collectors;

final class TableVisitViews {

    private TableVisitViews() {
    }

    static List<TableVisitView> of(
            List<TableVisit> visits, TableOrderRepository orders, TableBillPaymentRepository payments) {
        var ids = visits.stream().map(TableVisit::id).toList();
        var open = payments.openOfVisits(ids).stream()
            .collect(Collectors.toMap(TableBillPayment::visitId, Function.identity()));
        var byVisit = orders.ofVisits(ids).stream()
            .collect(Collectors.groupingBy(TableOrder::visitId));
        return visits.stream()
            .map(visit -> new TableVisitView(
                visit, new TableBill(byVisit.getOrDefault(visit.id(), List.of())), open.get(visit.id()), null,
                TableCompanyView.unknown(visit.id())))
            .toList();
    }
}
