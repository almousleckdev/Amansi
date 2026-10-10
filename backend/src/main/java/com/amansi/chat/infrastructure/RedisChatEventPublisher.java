package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.Party;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

@Component
class RedisChatEventPublisher implements ChatEventPublisher {

    static final String CHANNEL = "chat:events";

    private final StringRedisTemplate redis;
    private final ObjectMapper mapper;

    RedisChatEventPublisher(StringRedisTemplate redis, ObjectMapper mapper) {
        this.redis = redis;
        this.mapper = mapper;
    }

    @Override
    public void publish(ChatEvent event) {
        var destinations = event.audience().stream().map(Party::topic).distinct().toList();
        var payload = mapper.writeValueAsString(ChatEventPayload.of(event));
        redis.convertAndSend(CHANNEL, mapper.writeValueAsString(new ChatEventEnvelope(destinations, payload)));
    }
}
