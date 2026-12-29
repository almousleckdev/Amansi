package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderProgressed;
import com.amansi.deliverydispatch.application.DeliveryMilestoneReached;
import com.amansi.deliverydispatch.application.DeliveryRiderReleased;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
class OrderProgressListener {

    private final OrderProgressPusher pusher;

    OrderProgressListener(OrderProgressPusher pusher) {
        this.pusher = pusher;
    }

    @Async
    @TransactionalEventListener
    void on(OrderProgressed event) {
        pusher.push(event.orderId());
    }

    @Async
    @TransactionalEventListener
    void on(DeliveryMilestoneReached event) {
        pusher.push(event.orderId());
    }

    @Async
    @TransactionalEventListener
    void on(DeliveryRiderReleased event) {
        pusher.push(event.orderId());
    }
}
