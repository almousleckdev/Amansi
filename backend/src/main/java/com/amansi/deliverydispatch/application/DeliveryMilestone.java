package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum DeliveryMilestone {
    RIDER_ASSIGNED,
    PICKED_UP,
    ARRIVED_AT_CUSTOMER
}
