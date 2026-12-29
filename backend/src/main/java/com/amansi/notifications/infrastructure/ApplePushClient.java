package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.CallApp;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.IphoneCallPush;
import com.amansi.notifications.domain.PushOutcome;

import java.time.Instant;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

class ApplePushClient implements IphoneCallPush {

    private final ApplePushProperties properties;
    private final ApplePushConnection apple;

    ApplePushClient(ApplePushProperties properties, ApplePushConnection apple) {
        this.properties = properties;
        this.apple = apple;
    }

    @Override
    public boolean isConfigured() {
        return true;
    }

    @Override
    public PushOutcome ring(CallDevice iphone, UUID callId, Instant expiresAt) {
        var app = iphone.app() == CallApp.CUSTOMER ? properties.customerAppId() : properties.riderAppId();
        var environment = Objects.requireNonNullElse(iphone.appleEnvironment(), ApplePushEnvironment.PRODUCTION);
        return apple.deliver(new ApplePush(
            "call " + callId, iphone.token(), environment, "voip", app + ".voip", expiresAt, Map.of(
                "aps", Map.of(), "type", "INCOMING_CALL", "callId", callId.toString(),
                "expiresAt", expiresAt.toString())));
    }
}
