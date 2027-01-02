package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record PayableTableBill(UUID id, UUID customerId, UUID businessId, Money amount, TableBillPaymentStatus status) {
}
