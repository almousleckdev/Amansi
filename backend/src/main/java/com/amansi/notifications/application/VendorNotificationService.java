package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@Service
public class VendorNotificationService {

    private final NotificationRepository notifications;
    private final Clock clock;

    public VendorNotificationService(NotificationRepository notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    public Page<Notification> pageOf(PageRequest pageRequest) {
        return notifications.pageOf(currentBusiness(), pageRequest);
    }

    public long unreadCount() {
        return notifications.unreadCountOf(currentBusiness());
    }

    public void markRead(UUID notificationId) {
        if (!notifications.markRead(currentBusiness(), notificationId, clock.instant())) {
            throw new ResourceNotFoundException("notification not found");
        }
    }

    public void markAllRead() {
        notifications.markAllRead(currentBusiness(), clock.instant());
    }

    public void clear() {
        notifications.clearAll(currentBusiness(), clock.instant());
    }

    private static UUID currentBusiness() {
        return TenantContext.current().map(TenantId::value).orElseThrow(MissingTenantContextException::new);
    }
}
