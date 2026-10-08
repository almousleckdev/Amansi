package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatSocketIdentity;
import com.amansi.chat.domain.ChatTicketStore;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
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
class RedisChatTicketStore implements ChatTicketStore {

    private static final String SEPARATOR = "|";
    private static final int TICKET_BYTES = 32;

    private final StringRedisTemplate redis;
    private final SecureRandom random = new SecureRandom();

    RedisChatTicketStore(StringRedisTemplate redis) {
        this.redis = redis;
    }

    @Override
    public String issue(ChatSocketIdentity identity, Duration lifetime) {
        var bytes = new byte[TICKET_BYTES];
        random.nextBytes(bytes);
        var ticket = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        var party = identity.actor().party();
        var value = String.join(SEPARATOR,
            party.role().name(), party.id().toString(), identity.actor().accountId().toString(), identity.actorType(),
            identity.sessionId());
        redis.opsForValue().set(key(ticket), value, lifetime);
        return ticket;
    }

    @Override
    public Optional<ChatSocketIdentity> redeem(String ticket) {
        var value = redis.opsForValue().getAndDelete(key(ticket));
        if (value == null) {
            return Optional.empty();
        }
        var parts = value.split("\\|");
        if (parts.length != 5) {
            return Optional.empty();
        }
        var party = new Party(PartyRole.valueOf(parts[0]), UUID.fromString(parts[1]));
        return Optional.of(new ChatSocketIdentity(new ChatActor(party, UUID.fromString(parts[2])), parts[3], parts[4]));
    }

    private static String key(String ticket) {
        try {
            var digest = MessageDigest.getInstance("SHA-256").digest(ticket.getBytes(StandardCharsets.UTF_8));
            return "chat:ticket:" + HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException failure) {
            throw new IllegalStateException(failure);
        }
    }
}
