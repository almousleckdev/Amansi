package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.Party;
import com.amansi.platform.realtime.RealtimeBroadcaster;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

@Component
class RedisChatEventPublisher implements ChatEventPublisher {

    private final RealtimeBroadcaster broadcaster;
    private final ObjectMapper mapper;

    RedisChatEventPublisher(RealtimeBroadcaster broadcaster, ObjectMapper mapper) {
        this.broadcaster = broadcaster;
        this.mapper = mapper;
    }

    @Override
    public void publish(ChatEvent event) {
        var destinations = event.audience().stream().map(Party::topic).distinct().toList();
        broadcaster.broadcast(destinations, mapper.writeValueAsString(ChatEventPayload.of(event)));
    }
}
