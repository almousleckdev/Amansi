package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.AuthenticatedToken;

import java.util.Optional;

public final class AuthenticatedActorContext {

    private static final ThreadLocal<AuthenticatedToken> CURRENT = new ThreadLocal<>();

    private AuthenticatedActorContext() {
    }

    public static void set(AuthenticatedToken token) {
        CURRENT.set(token);
    }

    public static Optional<AuthenticatedToken> current() {
        return Optional.ofNullable(CURRENT.get());
    }

    public static void clear() {
        CURRENT.remove();
    }
}
