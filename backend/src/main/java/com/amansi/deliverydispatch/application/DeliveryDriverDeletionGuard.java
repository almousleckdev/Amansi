package com.amansi.deliverydispatch.application;

import com.amansi.driveridentity.application.DriverAccountDeletionRequested;
import com.amansi.deliverydispatch.domain.DeliveryDriverActivityReader;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class DeliveryDriverDeletionGuard {

    private static final String BLOCKED_MESSAGE = "the account cannot be deleted while work is still open";

    private final DeliveryDriverActivityReader activity;

    DeliveryDriverDeletionGuard(DeliveryDriverActivityReader activity) {
        this.activity = activity;
    }

    @EventListener
    void on(DriverAccountDeletionRequested event) {
        if (activity.hasOpenWork(event.driverId())) {
            throw new ConflictException(BLOCKED_MESSAGE, "ACCOUNT_DELETION_BLOCKED_ACTIVE_DELIVERY", Map.of());
        }
    }
}
