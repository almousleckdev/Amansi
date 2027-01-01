package com.amansi.cartordering.interfaces;

import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

public record VendorOrderCustomerResponse(@Nullable String name, @Nullable String avatarUrl) {

    static @Nullable VendorOrderCustomerResponse from(@Nullable CustomerSummary customer) {
        return customer == null ? null : new VendorOrderCustomerResponse(customer.name(), customer.avatarUrl());
    }
}
