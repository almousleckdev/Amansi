package com.amansi.chat.domain;

import java.util.UUID;

public interface ChatPartyDataEraser {
    void eraseFor(PartyRole role, UUID partyId);
}
