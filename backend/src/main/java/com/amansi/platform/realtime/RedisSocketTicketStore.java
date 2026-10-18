package com.amansi.platform.realtime;

import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Optional;
import java.util.UUID;

@Component
class RedisSocketTicketStore implements SocketTicketStore {

    private static final String SEPARATOR = "|";
    private static final String SEPARATOR_PATTERN = "\\|";
    private static final int TICKET_BYTES = 32;
    private static final int FIELDS = 6;

    private final StringRedisTemplate redis;
    private final SecureRandom random = new SecureRandom();

    RedisSocketTicketStore(StringRedisTemplate redis) {
        this.redis = redis;
    }

    @Override
    public String issue(SocketIdentity identity, Duration lifetime) {
        var bytes = new byte[TICKET_BYTES];
        random.nextBytes(bytes);
        var ticket = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        var value = String.join(SEPARATOR,
            identity.scope(), identity.actorType(), identity.accountId().toString(), identity.partyType(),
            identity.partyId().toString(), identity.sessionId());
        redis.opsForValue().set(key(ticket), value, lifetime);
        return ticket;
    }

    @Override
    public Optional<SocketIdentity> redeem(String ticket) {
        var value = redis.opsForValue().getAndDelete(key(ticket));
        if (value == null) {
            return Optional.empty();
        }
        var parts = value.split(SEPARATOR_PATTERN);
        if (parts.length != FIELDS) {
            return Optional.empty();
        }
        return Optional.of(new SocketIdentity(
            parts[0], parts[1], UUID.fromString(parts[2]), parts[3], UUID.fromString(parts[4]), parts[5]));
    }

    private static String key(String ticket) {
        try {
            var digest = MessageDigest.getInstance("SHA-256").digest(ticket.getBytes(StandardCharsets.UTF_8));
            return "realtime:ticket:" + HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException failure) {
            throw new IllegalStateException(failure);
        }
    }
}
