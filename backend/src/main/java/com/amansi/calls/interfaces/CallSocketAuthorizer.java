package com.amansi.calls.interfaces;

import com.amansi.calls.domain.CallTopic;
import com.amansi.chat.interfaces.ChatSocketScope;
import com.amansi.platform.realtime.SocketDestinationAuthorizer;
import com.amansi.platform.realtime.SocketIdentity;
import org.springframework.stereotype.Component;

@Component
class CallSocketAuthorizer implements SocketDestinationAuthorizer {

    @Override
    public String scope() {
        return ChatSocketScope.NAME;
    }

    @Override
    public boolean handlesSubscription(String destination) {
        return destination.startsWith(CallTopic.PREFIX);
    }

    @Override
    public boolean handlesSend(String destination) {
        return false;
    }

    @Override
    public boolean maySubscribe(SocketIdentity identity, String destination) {
        return destination.equals(CallTopic.PREFIX + identity.partyType() + "." + identity.partyId());
    }
}
