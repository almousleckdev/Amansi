package com.amansi.notifications.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.UUID;

public interface NotificationRepository {

    void insert(Notification notification);

    Page<Notification> pageOf(UUID recipientId, PageRequest pageRequest);

    long unreadCountOf(UUID recipientId);

    boolean markRead(UUID recipientId, UUID notificationId, Instant now);

    int markAllRead(UUID recipientId, Instant now);

    int clearAll(UUID recipientId, Instant now);
}
