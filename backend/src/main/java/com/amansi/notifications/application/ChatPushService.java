package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@NamedInterface
@Service
public class ChatPushService {

    private final PushDispatcher dispatcher;
    private final Clock clock;

    ChatPushService(PushDispatcher dispatcher, Clock clock) {
        this.dispatcher = dispatcher;
        this.clock = clock;
    }

    public void newMessage(UUID recipientId, UUID conversationId) {
        dispatcher.push(notificationOf(recipientId, NotificationType.CHAT_MESSAGE, conversationId));
    }

    public void newMessageOnPhones(UUID recipientId, UUID conversationId) {
        dispatcher.pushToPhones(notificationOf(recipientId, NotificationType.CHAT_MESSAGE, conversationId));
    }

    public void missedCall(UUID recipientId, UUID conversationId) {
        dispatcher.push(notificationOf(recipientId, NotificationType.MISSED_CALL, conversationId));
    }

    private Notification notificationOf(UUID recipientId, NotificationType type, UUID conversationId) {
        return Notification.create(
            recipientId, type, Map.of("conversationId", conversationId.toString()), clock.instant());
    }
}
