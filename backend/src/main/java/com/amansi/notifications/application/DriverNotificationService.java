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
public class DriverNotificationService {

    private final NotificationRepository notifications;
    private final Clock clock;

    public DriverNotificationService(NotificationRepository notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<Notification> pageOf(UUID driverId, PageRequest pageRequest) {
        return notifications.pageOf(driverId, pageRequest);
    }

    @Transactional(readOnly = true)
    public long unreadCountOf(UUID driverId) {
        return notifications.unreadCountOf(driverId);
    }

    @Transactional
    public void markRead(UUID driverId, UUID notificationId) {
        if (!notifications.markRead(driverId, notificationId, clock.instant())) {
            throw new ResourceNotFoundException("notification not found");
        }
    }

    @Transactional
    public void markAllRead(UUID driverId) {
        notifications.markAllRead(driverId, clock.instant());
    }
}
