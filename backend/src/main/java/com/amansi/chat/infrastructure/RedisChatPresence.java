package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Party;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
class RedisChatPresence implements ChatPresence {

    static final Duration SESSION_LIFETIME = Duration.ofSeconds(90);

    private final StringRedisTemplate redis;

    RedisChatPresence(StringRedisTemplate redis) {
        this.redis = redis;
    }

    @Override
    public boolean connected(Party party, String socketSessionId) {
        var key = key(party);
        var before = size(key);
        redis.opsForZSet().add(key, socketSessionId, expiry());
        redis.expire(key, SESSION_LIFETIME.multipliedBy(2));
        return before == 0;
    }

    @Override
    public boolean disconnected(Party party, String socketSessionId) {
        var key = key(party);
        redis.opsForZSet().remove(key, socketSessionId);
        return size(key) == 0;
    }

    @Override
    public void alive(Party party, String socketSessionId) {
        var key = key(party);
        redis.opsForZSet().add(key, socketSessionId, expiry());
        redis.expire(key, SESSION_LIFETIME.multipliedBy(2));
    }

    @Override
    public boolean isOnline(Party party) {
        return size(key(party)) > 0;
    }

    private long size(String key) {
        redis.opsForZSet().removeRangeByScore(key, Double.NEGATIVE_INFINITY, System.currentTimeMillis());
        var size = redis.opsForZSet().zCard(key);
        return size == null ? 0 : size;
    }

    private static double expiry() {
        return System.currentTimeMillis() + SESSION_LIFETIME.toMillis();
    }

    private static String key(Party party) {
        return "chat:presence:" + party.role() + ":" + party.id();
    }
}
