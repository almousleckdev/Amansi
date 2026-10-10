package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatSocketIdentity;
import com.amansi.chat.domain.ChatTicketStore;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.InvalidCredentialsException;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.Optional;

@Service
public class ChatTicketService {

    static final Duration LIFETIME = Duration.ofSeconds(30);

    private final ChatTicketStore store;
    private final TokenService tokens;

    ChatTicketService(ChatTicketStore store, TokenService tokens) {
        this.store = store;
        this.tokens = tokens;
    }

    public ChatTicket issue(ChatActor actor, ActorType actorType) {
        var sessionId = tokens.currentSessionId(actor.accountId(), actorType)
            .orElseThrow(() -> new InvalidCredentialsException("no active session"));
        var ticket = store.issue(new ChatSocketIdentity(actor, actorType.name(), sessionId), LIFETIME);
        return new ChatTicket(ticket, (int) LIFETIME.toSeconds(), actor.party().topic());
    }

    public Optional<ChatSocketIdentity> redeem(String ticket) {
        return store.redeem(ticket).filter(this::sessionIsCurrent);
    }

    public boolean sessionIsCurrent(ChatSocketIdentity identity) {
        return tokens.currentSessionId(identity.actor().accountId(), ActorType.valueOf(identity.actorType()))
            .filter(identity.sessionId()::equals)
            .isPresent();
    }
}
