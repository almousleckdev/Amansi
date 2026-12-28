package com.amansi.chat.application;

import com.amansi.chat.domain.Party;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public enum ConversationSide {
    CUSTOMER,
    RIDER;

    Party partyOf(UUID participantId) {
        return this == CUSTOMER ? Party.customer(participantId) : Party.rider(participantId);
    }
}
