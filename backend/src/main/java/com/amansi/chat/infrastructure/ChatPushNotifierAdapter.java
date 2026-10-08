package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatPushNotifier;
import com.amansi.chat.domain.Party;
import com.amansi.notifications.application.ChatPushService;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.UUID;

@Component
class ChatPushNotifierAdapter implements ChatPushNotifier {

    static final Duration QUIET_PERIOD = Duration.ofSeconds(20);

    private final ChatPushService push;
    private final StringRedisTemplate redis;

    ChatPushNotifierAdapter(ChatPushService push, StringRedisTemplate redis) {
        this.push = push;
        this.redis = redis;
    }

    @Override
    public void newMessage(Party recipient, UUID conversationId) {
        var key = "chat:push:" + conversationId + ":" + recipient.role() + ":" + recipient.id();
        if (Boolean.TRUE.equals(redis.opsForValue().setIfAbsent(key, "1", QUIET_PERIOD))) {
            push.newMessage(recipient.id(), conversationId);
        }
    }
}
