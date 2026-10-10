package com.amansi.cartordering.application;

import com.amansi.customeridentity.application.CustomerAccountDeletionRequested;
import com.amansi.cartordering.domain.OrderCustomerActivityReader;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class OrderCustomerDeletionGuard {

    private static final String BLOCKED_MESSAGE = "the account cannot be deleted while work is still open";

    private final OrderCustomerActivityReader activity;

    OrderCustomerDeletionGuard(OrderCustomerActivityReader activity) {
        this.activity = activity;
    }

    @EventListener
    void on(CustomerAccountDeletionRequested event) {
        if (activity.hasOpenWork(event.customerId())) {
            throw new ConflictException(BLOCKED_MESSAGE, "ACCOUNT_DELETION_BLOCKED_ACTIVE_ORDERS", Map.of());
        }
    }
}
