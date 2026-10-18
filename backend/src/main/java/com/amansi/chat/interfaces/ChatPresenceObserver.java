package com.amansi.chat.interfaces;

import com.amansi.chat.application.PresenceService;
import com.amansi.platform.realtime.SocketIdentity;
import com.amansi.platform.realtime.SocketSessionObserver;
import org.springframework.stereotype.Component;

@Component
class ChatPresenceObserver implements SocketSessionObserver {

    private final PresenceService presence;

    ChatPresenceObserver(PresenceService presence) {
        this.presence = presence;
    }

    @Override
    public void connected(SocketIdentity identity, String socketSessionId) {
        if (isChat(identity)) {
            presence.connected(ChatSocketActors.of(identity), socketSessionId);
        }
    }

    @Override
    public void alive(SocketIdentity identity, String socketSessionId) {
        if (isChat(identity)) {
            presence.alive(ChatSocketActors.of(identity), socketSessionId);
        }
    }

    @Override
    public void disconnected(SocketIdentity identity, String socketSessionId) {
        if (isChat(identity)) {
            presence.disconnected(ChatSocketActors.of(identity), socketSessionId);
        }
    }

    private static boolean isChat(SocketIdentity identity) {
        return ChatSocketScope.NAME.equals(identity.scope());
    }
}
