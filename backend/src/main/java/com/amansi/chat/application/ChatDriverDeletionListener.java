package com.amansi.chat.application;

import com.amansi.chat.domain.ChatPartyDataEraser;
import com.amansi.chat.domain.PartyRole;
import com.amansi.driveridentity.application.DriverAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ChatDriverDeletionListener {

    private final ChatPartyDataEraser eraser;

    ChatDriverDeletionListener(ChatPartyDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(PartyRole.RIDER, event.driverId());
    }
}
