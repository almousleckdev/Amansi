package com.amansi.paymentscommission.application;

import com.amansi.sharedkernel.Money;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TipReceived(UUID tipId, UUID driverId, String orderReference, Money amount) {
}
