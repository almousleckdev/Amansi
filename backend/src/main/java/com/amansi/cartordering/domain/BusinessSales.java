package com.amansi.cartordering.domain;

import java.util.UUID;

public record BusinessSales(
    UUID id, String name, long orders, long foodSales, long serviceFees, long driverFees, long total) {
}
