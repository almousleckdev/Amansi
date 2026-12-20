package com.amansi.chat.interfaces;

import com.amansi.platform.realtime.SocketDestinationAuthorizer;
import com.amansi.platform.realtime.SocketIdentity;
import org.springframework.stereotype.Component;

@Component
class ChatSocketAuthorizer implements SocketDestinationAuthorizer {

    static final String APPLICATION_PREFIX = "/app/chat/";
    static final String TOPIC_PREFIX = "/topic/chat.party.";

    @Override
    public String scope() {
        return ChatSocketScope.NAME;
    }

    @Override
    public boolean handlesSubscription(String destination) {
        return destination.startsWith(TOPIC_PREFIX) || destination.startsWith(APPLICATION_PREFIX);
    }

    @Override
    public boolean handlesSend(String destination) {
        return destination.startsWith(APPLICATION_PREFIX);
    }

    @Override
    public boolean maySubscribe(SocketIdentity identity, String destination) {
        return ChatSocketActors.of(identity).party().topic().equals(destination);
    }
}
