package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatSocketIdentity;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.WebSocketSession;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Component
class ChatSocketRegistry {

    private final Map<String, WebSocketSession> sockets = new ConcurrentHashMap<>();
    private final Map<String, ChatSocketIdentity> identities = new ConcurrentHashMap<>();

    void opened(WebSocketSession socket) {
        sockets.put(socket.getId(), socket);
    }

    void authenticated(String socketSessionId, ChatSocketIdentity identity) {
        identities.put(socketSessionId, identity);
    }

    void closed(String socketSessionId) {
        sockets.remove(socketSessionId);
        identities.remove(socketSessionId);
    }

    Map<String, ChatSocketIdentity> authenticatedSessions() {
        return Map.copyOf(identities);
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
