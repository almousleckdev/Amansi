package com.amansi.paymentscommission.application;

import com.amansi.sharedkernel.Money;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record PaymentRefunded(UUID customerId, UUID orderId, Money amount) {
}
