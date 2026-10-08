package com.amansi.chat.interfaces;

import com.amansi.chat.application.ChatTicketService;
import com.amansi.chat.application.PresenceService;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
class ChatSocketSessionGuard {

    private static final Logger LOG = LoggerFactory.getLogger(ChatSocketSessionGuard.class);
    private static final Duration CHECK_INTERVAL = Duration.ofSeconds(30);

    private final ChatSocketRegistry registry;
    private final ChatTicketService tickets;
    private final PresenceService presence;
    private final ThreadPoolTaskScheduler scheduler;

    ChatSocketSessionGuard(
            ChatSocketRegistry registry, ChatTicketService tickets, PresenceService presence,
            @Qualifier("chatHeartbeatScheduler") ThreadPoolTaskScheduler scheduler) {
        this.registry = registry;
        this.tickets = tickets;
        this.presence = presence;
        this.scheduler = scheduler;
    }

    @PostConstruct
    void start() {
        scheduler.scheduleWithFixedDelay(this::sweepSafely, CHECK_INTERVAL);
    }

    void sweep() {
        registry.authenticatedSessions().forEach((socketSessionId, identity) -> {
            if (tickets.sessionIsCurrent(identity)) {
                presence.alive(identity.actor(), socketSessionId);
            } else {
                registry.terminate(socketSessionId);
                presence.disconnected(identity.actor(), socketSessionId);
            }
        });
    }

    private void sweepSafely() {
        try {
            sweep();
        } catch (RuntimeException failure) {
            LOG.warn("the chat session sweep failed", failure);
        }
    }
}
