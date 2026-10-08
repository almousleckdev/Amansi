package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatSocketIdentity;

import java.security.Principal;

record ChatSocketPrincipal(ChatSocketIdentity identity) implements Principal {

    @Override
    public String getName() {
        var party = identity.actor().party();
        return party.role() + ":" + party.id() + ":" + identity.actor().accountId();
    }
}
