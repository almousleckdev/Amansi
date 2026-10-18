package com.amansi.platform.realtime;

import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.util.List;

@Component
class RedisRealtimeBroadcaster implements RealtimeBroadcaster {

    static final String CHANNEL = "realtime:events";

    private final StringRedisTemplate redis;
    private final ObjectMapper mapper;

    RedisRealtimeBroadcaster(StringRedisTemplate redis, ObjectMapper mapper) {
        this.redis = redis;
        this.mapper = mapper;
    }

    @Override
    public void broadcast(List<String> destinations, String payload) {
        redis.convertAndSend(CHANNEL, mapper.writeValueAsString(new RealtimeEnvelope(destinations, payload)));
    }
}
