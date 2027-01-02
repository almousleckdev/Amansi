package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public interface TablePaymentStopper {

    void stop(UUID billId);
}
