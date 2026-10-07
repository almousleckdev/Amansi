package com.amansi.cartordering.domain;

import java.util.UUID;

public record LocationSales(UUID id, String name, long orders, long foodSales) {
}
