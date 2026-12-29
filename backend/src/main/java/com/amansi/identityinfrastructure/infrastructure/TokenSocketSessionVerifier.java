package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.SessionId;
import com.amansi.platform.realtime.SocketSessionVerifier;
import org.springframework.stereotype.Component;

import java.util.Optional;
import java.util.UUID;

@Component
class TokenSocketSessionVerifier implements SocketSessionVerifier {

    private final TokenService tokens;

    TokenSocketSessionVerifier(TokenService tokens) {
        this.tokens = tokens;
    }

    @Override
    public Optional<String> requestingSessionId(UUID accountId, String actorType) {
        return AuthenticatedActorContext.current()
            .filter(actor -> actor.accountId().equals(accountId) && actor.actorType() == ActorType.valueOf(actorType))
            .map(AuthenticatedToken::session)
            .map(SessionId::value);
    }

    @Override
    public boolean isCurrent(UUID accountId, String actorType, String sessionId) {
        return tokens.isCurrentSession(accountId, ActorType.valueOf(actorType), sessionId);
    }
}
