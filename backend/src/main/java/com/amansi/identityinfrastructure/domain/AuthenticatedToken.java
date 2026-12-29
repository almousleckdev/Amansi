package com.amansi.identityinfrastructure.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record AuthenticatedToken(UUID accountId, ActorType actorType, TokenPurpose purpose, @Nullable SessionId session) {

    public AuthenticatedToken(UUID accountId, ActorType actorType, TokenPurpose purpose) {
        this(accountId, actorType, purpose, null);
    }

    public SessionSlot slot() {
        return session == null ? SessionSlot.MAIN : session.slot();
    }
}
