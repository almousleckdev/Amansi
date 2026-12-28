package com.amansi.calls.application;

import com.amansi.calls.domain.CallParty;
import com.amansi.chat.application.ConversationSide;

final class ConversationSides {

    private ConversationSides() {
    }

    static ConversationSide of(CallParty party) {
        return switch (party.role()) {
            case CUSTOMER -> ConversationSide.CUSTOMER;
            case RIDER -> ConversationSide.RIDER;
        };
    }
}
