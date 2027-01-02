package com.amansi.cartordering.domain;

import java.util.UUID;

public record PaidTableBill(UUID businessId, UUID visitId, int tableNumber) {
}
