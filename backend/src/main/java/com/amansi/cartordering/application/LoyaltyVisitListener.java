package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.loyalty.application.LoyaltyVisitService;
import com.amansi.loyalty.domain.CountedVisit;
import com.amansi.loyalty.domain.VisitKind;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class LoyaltyVisitListener {

    private final OrderSystemRepository orders;
    private final LoyaltyVisitService loyalty;

    LoyaltyVisitListener(OrderSystemRepository orders, LoyaltyVisitService loyalty) {
        this.orders = orders;
        this.loyalty = loyalty;
    }

    @ApplicationModuleListener
    void on(OrderReachedCustomer event) {
        orders.paidFoodOf(event.orderId()).ifPresent(food -> loyalty.record(new CountedVisit(
            VisitKind.DELIVERY, event.orderId(), food.businessId(), food.customerId(), food.locationId(),
            food.businessName(), food.amountMinorUnits(), food.finishedAt())));
    }

    @ApplicationModuleListener
    void on(TableVisitEnded event) {
        event.paidByCustomer().forEach((customerId, amount) -> loyalty.record(new CountedVisit(
            VisitKind.TABLE, event.visitId(), event.businessId(), customerId, event.locationId(), event.businessName(),
            amount, event.closedAt())));
    }
}
