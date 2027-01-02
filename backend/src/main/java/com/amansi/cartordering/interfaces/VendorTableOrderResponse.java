package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.VendorTableOrder;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record VendorTableOrderResponse(
    UUID visitId, int tableNumber, String locationName, @Nullable VendorOrderCustomerResponse customer,
    TableOrderResponse order) {

    static VendorTableOrderResponse from(VendorTableOrder described, TableOrderWindows windows) {
        return new VendorTableOrderResponse(
            described.visit().id(), described.visit().tableNumber(), described.visit().locationName(),
            VendorOrderCustomerResponse.from(described.customer()),
            TableOrderResponse.from(described.order(), windows, null, null));
    }
}
