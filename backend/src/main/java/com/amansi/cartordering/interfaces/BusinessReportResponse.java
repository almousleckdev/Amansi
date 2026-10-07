package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.BusinessSales;
import java.util.List;
import java.util.UUID;

public record BusinessReportResponse(
    UUID id, String name, long orders, long foodSales, long serviceFees, long driverFees, long total) {

    static List<BusinessReportResponse> of(List<BusinessSales> businesses) {
        return businesses.stream()
            .map(b -> new BusinessReportResponse(
                b.id(), b.name(), b.orders(), b.foodSales(), b.serviceFees(), b.driverFees(), b.total()))
            .toList();
    }
}
