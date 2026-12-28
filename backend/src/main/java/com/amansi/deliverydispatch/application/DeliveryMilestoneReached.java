package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DeliveryMilestoneReached(UUID customerId, UUID orderId, String orderReference, DeliveryMilestone milestone) {
}
