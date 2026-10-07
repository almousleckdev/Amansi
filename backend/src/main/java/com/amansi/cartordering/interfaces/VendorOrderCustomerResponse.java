package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

public record VendorOrderCustomerResponse(@Nullable String name, @Nullable String avatarUrl) {
}
