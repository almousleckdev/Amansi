package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public interface DeliveryWithdrawal {

    void withdraw(UUID orderId);
}
