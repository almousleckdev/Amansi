package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatPushNotifier;
import com.amansi.chat.domain.Party;
import com.amansi.notifications.application.ChatPushService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.UUID;

@Component
class ChatPushNotifierAdapter implements ChatPushNotifier {

    private static final Logger LOG = LoggerFactory.getLogger(ChatPushNotifierAdapter.class);

    static final Duration QUIET_PERIOD = Duration.ofSeconds(20);

    private final ChatPushService push;
    private final StringRedisTemplate redis;

    ChatPushNotifierAdapter(ChatPushService push, StringRedisTemplate redis) {
        this.push = push;
        this.redis = redis;
    }

    @Override
    public void newMessage(Party recipient, UUID conversationId) {
        unlessJustNotified(recipient, conversationId, () -> push.newMessage(recipient.id(), conversationId));
    }

    @Override
    public void newMessageOnPhones(Party recipient, UUID conversationId) {
        unlessJustNotified(recipient, conversationId, () -> push.newMessageOnPhones(recipient.id(), conversationId));
    }

    private void unlessJustNotified(Party recipient, UUID conversationId, Runnable notify) {
        var key = "chat:push:" + conversationId + ":" + recipient.role() + ":" + recipient.id();
        if (Boolean.TRUE.equals(redis.opsForValue().setIfAbsent(key, "1", QUIET_PERIOD))) {
            notify.run();
        } else {
            LOG.info("chat push skipped, {} {} was already notified in the last {}s", recipient.role(), recipient.id(), QUIET_PERIOD.toSeconds());
        }
    }

    @Override
    public void missedCall(Party recipient, UUID conversationId) {
        push.missedCall(recipient.id(), conversationId);
    }
}
