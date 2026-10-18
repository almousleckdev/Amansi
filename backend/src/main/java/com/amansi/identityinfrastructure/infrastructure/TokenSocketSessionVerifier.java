package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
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
    public Optional<String> currentSessionId(UUID accountId, String actorType) {
        return tokens.currentSessionId(accountId, ActorType.valueOf(actorType));
    }
}
