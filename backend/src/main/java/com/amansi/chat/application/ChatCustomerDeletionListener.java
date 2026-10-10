package com.amansi.chat.application;

import com.amansi.chat.domain.ChatPartyDataEraser;
import com.amansi.chat.domain.PartyRole;
import com.amansi.customeridentity.application.CustomerAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ChatCustomerDeletionListener {

    private final ChatPartyDataEraser eraser;

    ChatCustomerDeletionListener(ChatPartyDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(PartyRole.CUSTOMER, event.customerId());
    }
}
