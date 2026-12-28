package com.amansi.calls.interfaces;

import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRole;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.security.authorization.AuthorizationDeniedException;
import org.springframework.stereotype.Component;

@Component
class CallActorResolver {

    CallParty current() {
        var token = AuthenticatedActorContext.current().orElseThrow();
        return switch (token.actorType()) {
            case CUSTOMER -> new CallParty(CallRole.CUSTOMER, token.accountId());
            case DRIVER -> new CallParty(CallRole.RIDER, token.accountId());
            case VENDOR_STAFF, PLATFORM_ADMIN ->
                throw new AuthorizationDeniedException("only a customer and a rider can call each other");
        };
    }
}
