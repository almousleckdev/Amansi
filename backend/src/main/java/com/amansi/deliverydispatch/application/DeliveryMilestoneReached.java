package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DeliveryMilestoneReached(UUID customerId, String orderReference, DeliveryMilestone milestone) {
}
