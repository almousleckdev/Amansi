package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.IphoneCallPush;
import com.amansi.notifications.domain.PushOutcome;

import java.time.Instant;
import java.util.UUID;

class UnavailableIphoneCallPush implements IphoneCallPush {

    @Override
    public boolean isConfigured() {
        return false;
    }

    @Override
    public PushOutcome ring(CallDevice iphone, UUID callId, Instant expiresAt) {
        return PushOutcome.FAILED;
    }
}
