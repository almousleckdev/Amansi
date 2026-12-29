package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class AccountNotificationService {

    private final NotificationRepository notifications;
    private final Clock clock;

    public AccountNotificationService(NotificationRepository notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<Notification> pageOf(UUID accountId, PageRequest pageRequest) {
        return notifications.pageOf(accountId, pageRequest);
    }

    @Transactional(readOnly = true)
    public long unreadCountOf(UUID accountId) {
        return notifications.unreadCountOf(accountId);
    }

    @Transactional
    public void markRead(UUID accountId, UUID notificationId) {
        if (!notifications.markRead(accountId, notificationId, clock.instant())) {
            throw new ResourceNotFoundException("notification not found");
        }
    }

    @Transactional
    public void markAllRead(UUID accountId) {
        notifications.markAllRead(accountId, clock.instant());
    }

    @Transactional
    public void clear(UUID accountId) {
        notifications.clearAll(accountId, clock.instant());
    }
}
