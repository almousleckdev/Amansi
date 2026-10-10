package com.amansi.chat.application;

import com.amansi.chat.domain.ChatPartyDataEraser;
import com.amansi.chat.domain.PartyRole;
import com.amansi.vendormanagement.application.VendorBusinessClosed;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ChatBusinessClosureListener {

    private final ChatPartyDataEraser eraser;

    ChatBusinessClosureListener(ChatPartyDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        eraser.eraseFor(PartyRole.VENDOR, event.businessId());
    }
}
