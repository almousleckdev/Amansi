package com.amansi.notifications.application;

import com.amansi.booking.application.BookingProgressed;
import com.amansi.booking.application.BookingReminderDue;
import com.amansi.cartordering.application.OrderProgressed;
import com.amansi.deliverydispatch.application.DeliveryMilestoneReached;
import com.amansi.deliverydispatch.application.DeliveryRiderReleased;
import com.amansi.notifications.domain.ProgressSubject;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
class ProgressCardListener {

    private final ProgressCardPusher pusher;

    ProgressCardListener(ProgressCardPusher pusher) {
        this.pusher = pusher;
    }

    @Async
    @TransactionalEventListener
    void on(OrderProgressed event) {
        pusher.push(ProgressSubject.ORDER, event.orderId());
    }

    @Async
    @TransactionalEventListener
    void on(DeliveryMilestoneReached event) {
        pusher.push(ProgressSubject.ORDER, event.orderId());
    }

    @Async
    @TransactionalEventListener
    void on(DeliveryRiderReleased event) {
        pusher.push(ProgressSubject.ORDER, event.orderId());
    }

    @Async
    @TransactionalEventListener
    void on(BookingProgressed event) {
        pusher.push(ProgressSubject.BOOKING, event.bookingId());
    }

    @Async
    @TransactionalEventListener
    void on(BookingReminderDue event) {
        switch (event.reminder()) {
            case TABLE_SOON, TIME_TO_LEAVE -> pusher.announce(ProgressSubject.BOOKING, event.bookingId());
            case TABLE_READY, CARD_OVER -> pusher.push(ProgressSubject.BOOKING, event.bookingId());
            default -> { }
        }
    }
}
