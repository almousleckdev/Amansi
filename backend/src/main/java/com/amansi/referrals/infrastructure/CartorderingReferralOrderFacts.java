package com.amansi.referrals.infrastructure;

import com.amansi.cartordering.application.CustomerOrderFacts;
import com.amansi.referrals.domain.QualifyingOrder;
import com.amansi.referrals.domain.ReferralOrderFacts;
import org.springframework.stereotype.Component;

import java.util.Optional;
import java.util.UUID;

@Component
class CartorderingReferralOrderFacts implements ReferralOrderFacts {

    private final CustomerOrderFacts orders;

    CartorderingReferralOrderFacts(CustomerOrderFacts orders) {
        this.orders = orders;
    }

    @Override
    public boolean hasOrdered(UUID customerId) {
        return orders.hasOrdered(customerId);
    }

    @Override
    public boolean hasReceivedAnOrder(UUID customerId) {
        return orders.hasReceivedAnOrder(customerId);
    }

    @Override
    public boolean hasPaidOrderInProgress(UUID customerId) {
        return orders.hasPaidOrderInProgress(customerId);
    }

    @Override
    public Optional<QualifyingOrder> firstQualifyingOrder(UUID customerId, long minimumFoodSubtotalMinorUnits) {
        return orders.firstDeliveredOrder(customerId, minimumFoodSubtotalMinorUnits)
            .map(order -> new QualifyingOrder(order.orderId(), order.foodSubtotalMinorUnits()));
    }
}
