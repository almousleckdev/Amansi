package com.amansi.chat.interfaces;

import com.amansi.chat.application.PresenceService;
import org.springframework.context.event.EventListener;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.messaging.SessionConnectedEvent;
import org.springframework.web.socket.messaging.SessionDisconnectEvent;

@Component
class ChatSocketLifecycleListener {

    private final PresenceService presence;
    private final ChatSocketRegistry registry;

    ChatSocketLifecycleListener(PresenceService presence, ChatSocketRegistry registry) {
        this.presence = presence;
        this.registry = registry;
    }

    @EventListener
    void on(SessionConnectedEvent event) {
        if (event.getUser() instanceof ChatSocketPrincipal principal) {
            var accessor = StompHeaderAccessor.wrap(event.getMessage());
            presence.connected(principal.identity().actor(), accessor.getSessionId());
        }
    }

    @EventListener
    void on(SessionDisconnectEvent event) {
        registry.closed(event.getSessionId());
        if (event.getUser() instanceof ChatSocketPrincipal principal) {
            presence.disconnected(principal.identity().actor(), event.getSessionId());
        }
    }
}
