package com.amansi.calls.application;

import com.amansi.calls.domain.CallDataEraser;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRole;
import com.amansi.customeridentity.application.CustomerAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class CallCustomerDeletionListener {

    private final CallDataEraser eraser;

    CallCustomerDeletionListener(CallDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(new CallParty(CallRole.CUSTOMER, event.customerId()));
    }
}
