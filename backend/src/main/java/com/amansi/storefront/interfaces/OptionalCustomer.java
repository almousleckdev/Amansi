package com.amansi.storefront.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

final class OptionalCustomer {

    private OptionalCustomer() {
    }

    static @Nullable UUID id() {
        return AuthenticatedActorContext.current().map(actor -> actor.accountId()).orElse(null);
    }
}
