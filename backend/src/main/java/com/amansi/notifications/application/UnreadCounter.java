package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationRepository;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
class UnreadCounter {

    private final NotificationRepository notifications;
    private final UnreadChatCounter chats;

    UnreadCounter(NotificationRepository notifications, UnreadChatCounter chats) {
        this.notifications = notifications;
        this.chats = chats;
    }

    int unreadOf(UUID accountId) {
        return Math.toIntExact(notifications.unreadCountOf(accountId) + chats.unreadOf(accountId));
    }
}
