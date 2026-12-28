package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.platform.api.SessionReplacedException;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.CallApp;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.PushPlatform;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class CallDeviceService {

    private final CallDeviceRepository devices;
    private final TokenService sessions;
    private final Clock clock;

    CallDeviceService(CallDeviceRepository devices, TokenService sessions, Clock clock) {
        this.devices = devices;
        this.sessions = sessions;
        this.clock = clock;
    }

    @Transactional
    public void register(
            UUID accountId, CallApp app, PushPlatform platform, String token, @Nullable ApplePushEnvironment environment) {
        var session = sessions.currentSessionId(accountId, app.user()).orElseThrow(SessionReplacedException::new);
        devices.replace(new CallDevice(accountId, app, platform, token, environment, session, clock.instant()));
    }

    @Transactional
    public void unregister(UUID accountId) {
        devices.deleteByAccountId(accountId);
    }
}
