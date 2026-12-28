package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRinger;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.notifications.application.CallPushService;
import org.springframework.stereotype.Component;

@Component
class PushCallRinger implements CallRinger {

    private final CallPushService push;

    PushCallRinger(CallPushService push) {
        this.push = push;
    }

    @Override
    public boolean canRing(CallParty party) {
        return push.canRing(party.id());
    }

    @Override
    public void ring(VoiceCall call) {
        push.ring(call.callee().id(), call.id(), call.deadlineAt());
    }

    @Override
    public void stopRinging(VoiceCall call) {
        push.stopRinging(call.callee().id(), call.id());
    }
}
