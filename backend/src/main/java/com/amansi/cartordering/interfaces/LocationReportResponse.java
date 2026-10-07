package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.LocationSales;
import java.util.List;
import java.util.UUID;

public record LocationReportResponse(UUID id, String name, long orders, long foodSales) {

    static List<LocationReportResponse> of(List<LocationSales> locations) {
        return locations.stream().map(l -> new LocationReportResponse(l.id(), l.name(), l.orders(), l.foodSales())).toList();
    }
}
