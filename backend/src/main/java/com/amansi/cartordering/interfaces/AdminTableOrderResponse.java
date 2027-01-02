package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.domain.AdminTableOrder;

import java.util.UUID;

public record AdminTableOrderResponse(
    UUID businessId, String businessName, String locationName, int tableNumber, TableOrderResponse order) {

    static AdminTableOrderResponse from(AdminTableOrder found, TableOrderWindows windows) {
        var order = found.order();
        return new AdminTableOrderResponse(
            order.businessId(), order.businessDisplayName(), order.locationName(), found.tableNumber(),
            TableOrderResponse.from(order, windows, null, null));
    }
}
