package com.amansi.chat.infrastructure;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.connection.Message;
import org.springframework.data.redis.connection.MessageListener;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.nio.charset.StandardCharsets;

@Component
class RedisChatEventRelay implements MessageListener {

    private static final Logger LOG = LoggerFactory.getLogger(RedisChatEventRelay.class);

    private final SimpMessagingTemplate messaging;
    private final ObjectMapper mapper;

    RedisChatEventRelay(SimpMessagingTemplate messaging, ObjectMapper mapper) {
        this.messaging = messaging;
        this.mapper = mapper;
    }

    @Override
    public void onMessage(Message message, byte[] pattern) {
        try {
            var envelope = mapper.readValue(new String(message.getBody(), StandardCharsets.UTF_8), ChatEventEnvelope.class);
            envelope.destinations().forEach(destination -> messaging.convertAndSend(destination, envelope.payload()));
        } catch (RuntimeException failure) {
            LOG.warn("a chat event could not be relayed", failure);
        }
    }
}
