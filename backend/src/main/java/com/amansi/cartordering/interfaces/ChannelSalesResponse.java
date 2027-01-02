package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.ChannelSales;

public record ChannelSalesResponse(long orders, long foodSales) {

    static ChannelSalesResponse of(ChannelSales sales) {
        return new ChannelSalesResponse(sales.orders(), sales.foodSales());
    }
}
