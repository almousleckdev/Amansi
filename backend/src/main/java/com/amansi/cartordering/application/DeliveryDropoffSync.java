package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public interface DeliveryDropoffSync {

    void sync(UUID orderId, DropoffDetailsChange details);
}
