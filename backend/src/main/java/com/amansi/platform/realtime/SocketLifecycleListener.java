package com.amansi.platform.realtime;

import org.springframework.context.event.EventListener;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.messaging.SessionConnectedEvent;
import org.springframework.web.socket.messaging.SessionDisconnectEvent;

import java.util.List;

@Component
class SocketLifecycleListener {

    private final List<SocketSessionObserver> observers;
    private final SocketRegistry registry;

    SocketLifecycleListener(List<SocketSessionObserver> observers, SocketRegistry registry) {
        this.observers = observers;
        this.registry = registry;
    }

    @EventListener
    void on(SessionConnectedEvent event) {
        if (event.getUser() instanceof SocketPrincipal principal) {
            var socketSessionId = StompHeaderAccessor.wrap(event.getMessage()).getSessionId();
            observers.forEach(observer -> observer.connected(principal.identity(), socketSessionId));
        }
    }

    @EventListener
    void on(SessionDisconnectEvent event) {
        registry.closed(event.getSessionId());
        if (event.getUser() instanceof SocketPrincipal principal) {
            observers.forEach(observer -> observer.disconnected(principal.identity(), event.getSessionId()));
        }
    }
}
