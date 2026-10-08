package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Component
class NotificationPublisher {

    private final NotificationRepository notifications;
    private final PushDispatcher push;

    NotificationPublisher(NotificationRepository notifications, PushDispatcher push) {
        this.notifications = notifications;
        this.push = push;
    }

    void publish(Notification notification) {
        notifications.insert(notification);
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            push.push(notification);
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                push.push(notification);
            }
        });
    }
}
