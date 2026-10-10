package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record VendorOrderDetail(Order order, @Nullable Instant respondBy) {
}
