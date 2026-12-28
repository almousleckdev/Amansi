package com.amansi.calls;

import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.IphoneCallPush;
import com.amansi.notifications.domain.PushOutcome;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;

public class RecordingIphoneCallPush implements IphoneCallPush {

    private final List<UUID> rung = new CopyOnWriteArrayList<>();

    @Override
    public boolean isConfigured() {
        return true;
    }

    @Override
    public PushOutcome ring(CallDevice iphone, UUID callId, Instant expiresAt) {
        rung.add(callId);
        return PushOutcome.DELIVERED;
    }

    public long rungFor(UUID callId) {
        return rung.stream().filter(callId::equals).count();
    }
}
