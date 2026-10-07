package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.ProductSales;
import java.util.List;

public record ProductReportResponse(String name, long quantity, long foodSales) {

    static List<ProductReportResponse> of(List<ProductSales> products) {
        return products.stream().map(p -> new ProductReportResponse(p.name(), p.quantity(), p.foodSales())).toList();
    }
}
