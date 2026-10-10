package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatActor;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import org.springframework.stereotype.Component;

@Component
class ChatActorResolver {

    ChatActor current() {
        var token = AuthenticatedActorContext.current().orElseThrow();
        return switch (token.actorType()) {
            case CUSTOMER -> ChatActor.customer(token.accountId());
            case DRIVER -> ChatActor.rider(token.accountId());
            case VENDOR_STAFF -> ChatActor.vendor(
                TenantContext.current().orElseThrow(MissingTenantContextException::new).value(), token.accountId());
            case PLATFORM_ADMIN -> throw new AuthorizationDeniedException("staff use the support inbox");
        };
    }

    ActorType currentType() {
        return AuthenticatedActorContext.current().orElseThrow().actorType();
    }
}
