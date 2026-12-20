package com.amansi.platform.realtime;

import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.WebSocketSession;

import java.io.IOException;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

@Component
class SocketRegistry {

    private final Map<String, WebSocketSession> sockets = new ConcurrentHashMap<>();
    private final Map<String, SocketIdentity> identities = new ConcurrentHashMap<>();
    private final Map<String, Set<String>> subscriptions = new ConcurrentHashMap<>();

    void opened(WebSocketSession socket) {
        sockets.put(socket.getId(), socket);
    }

    void authenticated(String socketSessionId, SocketIdentity identity) {
        identities.put(socketSessionId, identity);
    }

    void closed(String socketSessionId) {
        sockets.remove(socketSessionId);
        identities.remove(socketSessionId);
        subscriptions.remove(socketSessionId);
    }

    Map<String, SocketIdentity> authenticatedSessions() {
        return Map.copyOf(identities);
    }

    int subscribed(String socketSessionId, String subscriptionId) {
        var active = subscriptions.computeIfAbsent(socketSessionId, id -> ConcurrentHashMap.newKeySet());
        active.add(subscriptionId);
        return active.size();
    }

    void unsubscribed(String socketSessionId, String subscriptionId) {
        var active = subscriptions.get(socketSessionId);
        if (active != null) {
            active.remove(subscriptionId);
        }
    }

    void terminate(String socketSessionId) {
        var socket = sockets.get(socketSessionId);
        closed(socketSessionId);
        if (socket != null) {
            try {
                socket.close(CloseStatus.POLICY_VIOLATION);
            } catch (IOException ignored) {
                return;
            }
        }
    }
}
