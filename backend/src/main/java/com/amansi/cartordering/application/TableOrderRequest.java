package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PaymentMethod;
import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.UUID;

public record TableOrderRequest(
    PaymentMethod payment, List<RequestedTableLine> lines, Money expectedTotal, UUID requestId) {
}
