package com.amansi.notifications.domain;

import java.time.Instant;
import java.util.UUID;

public interface IphoneCallPush {

    boolean isConfigured();

    PushOutcome ring(CallDevice iphone, UUID callId, Instant expiresAt);
}
