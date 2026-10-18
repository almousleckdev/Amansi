package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import com.amansi.platform.realtime.SocketIdentity;

final class ChatSocketActors {

    private ChatSocketActors() {
    }

    static ChatActor of(SocketIdentity identity) {
        return new ChatActor(new Party(PartyRole.valueOf(identity.partyType()), identity.partyId()), identity.accountId());
    }
}
