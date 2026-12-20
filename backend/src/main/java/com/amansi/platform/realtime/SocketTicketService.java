package com.amansi.platform.realtime;

import com.amansi.platform.api.InvalidCredentialsException;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.Optional;
import java.util.UUID;

@Service
public class SocketTicketService {

    static final Duration LIFETIME = Duration.ofSeconds(30);

    private final SocketTicketStore store;
    private final SocketSessionVerifier sessions;

    SocketTicketService(SocketTicketStore store, SocketSessionVerifier sessions) {
        this.store = store;
        this.sessions = sessions;
    }

    public SocketTicket issue(String scope, String actorType, UUID accountId, String partyType, UUID partyId) {
        var sessionId = sessions.currentSessionId(accountId, actorType)
            .orElseThrow(() -> new InvalidCredentialsException("no active session"));
        var identity = new SocketIdentity(scope, actorType, accountId, partyType, partyId, sessionId);
        return new SocketTicket(store.issue(identity, LIFETIME), (int) LIFETIME.toSeconds());
    }

    public Optional<SocketIdentity> redeem(String ticket) {
        return store.redeem(ticket).filter(this::isCurrent);
    }

    public boolean isCurrent(SocketIdentity identity) {
        return sessions.currentSessionId(identity.accountId(), identity.actorType())
            .filter(identity.sessionId()::equals)
            .isPresent();
    }
}
