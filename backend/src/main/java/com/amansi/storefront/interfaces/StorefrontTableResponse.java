package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.StorefrontTable;

public record StorefrontTableResponse(int number, int seats, StorefrontLocationResponse location) {

    static StorefrontTableResponse from(StorefrontTable table) {
        return new StorefrontTableResponse(table.number(), table.seats(), StorefrontLocationResponse.from(table.location()));
    }
}
