package com.amansi.platformadmin.application;

import java.util.Optional;

public final class AdminActorContext {

    private static final ThreadLocal<ResolvedAdminActor> CURRENT = new ThreadLocal<>();

    private AdminActorContext() {
    }

    public static void set(ResolvedAdminActor actor) {
        CURRENT.set(actor);
    }

    public static Optional<ResolvedAdminActor> current() {
        return Optional.ofNullable(CURRENT.get());
    }

    public static void clear() {
        CURRENT.remove();
    }
}
