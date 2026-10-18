package com.amansi.platform.realtime;

import java.security.Principal;

public record SocketPrincipal(SocketIdentity identity) implements Principal {

    @Override
    public String getName() {
        return identity.scope() + ":" + identity.partyType() + ":" + identity.partyId() + ":" + identity.accountId();
    }
}
