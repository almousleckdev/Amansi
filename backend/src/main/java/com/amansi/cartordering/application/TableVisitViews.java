package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;

import java.util.List;
import java.util.stream.Collectors;

final class TableVisitViews {

    private TableVisitViews() {
    }

    static List<TableVisitView> of(List<TableVisit> visits, TableOrderRepository orders) {
        var byVisit = orders.ofVisits(visits.stream().map(TableVisit::id).toList()).stream()
            .collect(Collectors.groupingBy(TableOrder::visitId));
        return visits.stream()
            .map(visit -> new TableVisitView(visit, new TableBill(byVisit.getOrDefault(visit.id(), List.of())), null))
            .toList();
    }
}
