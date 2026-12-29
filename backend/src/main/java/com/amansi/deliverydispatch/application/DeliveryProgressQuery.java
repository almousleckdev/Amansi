package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class DeliveryProgressQuery {

    private final CustomerDeliveryService deliveries;

    DeliveryProgressQuery(CustomerDeliveryService deliveries) {
        this.deliveries = deliveries;
    }

    public Optional<DeliveryProgress> find(UUID customerId, UUID orderId) {
        try {
            var tracking = deliveries.trackingOf(customerId, orderId);
            return milestoneOf(tracking.task().status())
                .map(milestone -> new DeliveryProgress(milestone, tracking.arrival()));
        } catch (ResourceNotFoundException notDispatchedYet) {
            return Optional.empty();
        }
    }

    private static Optional<DeliveryMilestone> milestoneOf(DeliveryStatus status) {
        return switch (status) {
            case ASSIGNED, EN_ROUTE_TO_VENDOR -> Optional.of(DeliveryMilestone.RIDER_ASSIGNED);
            case ARRIVED_AT_VENDOR -> Optional.of(DeliveryMilestone.ARRIVED_AT_RESTAURANT);
            case PICKED_UP, EN_ROUTE_TO_CUSTOMER -> Optional.of(DeliveryMilestone.PICKED_UP);
            case ARRIVED_AT_CUSTOMER, DELIVERED -> Optional.of(DeliveryMilestone.ARRIVED_AT_CUSTOMER);
            case UNASSIGNED, DISPATCH_FAILED, CANCELLED -> Optional.empty();
        };
    }
}
