package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.IphoneCallPush;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.function.Function;

@NamedInterface
@Service
public class CallPushService {

    private static final Logger LOG = LoggerFactory.getLogger(CallPushService.class);
    private static final int STOP_LIFETIME_SECONDS = 60;

    private final CallDeviceRepository devices;
    private final IphoneCallPush iphones;
    private final PushSender androids;
    private final TokenService sessions;
    private final Clock clock;

    CallPushService(
            CallDeviceRepository devices, IphoneCallPush iphones, PushSender androids, TokenService sessions, Clock clock) {
        this.devices = devices;
        this.iphones = iphones;
        this.androids = androids;
        this.sessions = sessions;
        this.clock = clock;
    }

    public boolean canRing(UUID accountId) {
        var registered = devices.findByAccountId(accountId);
        if (registered.isEmpty()) {
            LOG.info("{} cannot be rung: no phone is registered for calls", accountId);
            return false;
        }
        var phone = registered.filter(this::isSignedIn);
        if (phone.isEmpty()) {
            LOG.info("{} cannot be rung: the phone was registered by an earlier sign-in", accountId);
            return false;
        }
        if (phone.get().platform() == PushPlatform.IOS && !iphones.isConfigured()) {
            LOG.warn("{} cannot be rung: it is an iPhone and the Apple push settings are missing", accountId);
            return false;
        }
        return true;
    }

    public void ring(UUID accountId, UUID callId, Instant expiresAt) {
        push(accountId, callId, device -> device.platform() == PushPlatform.IOS
            ? iphones.ring(device, callId, expiresAt)
            : sendToAndroid(
                device, Map.of("type", "INCOMING_CALL", "callId", callId.toString(), "expiresAt", expiresAt.toString()),
                Math.max(1, (int) Duration.between(clock.instant(), expiresAt).toSeconds())));
    }

    public void stopRinging(UUID accountId, UUID callId) {
        push(accountId, callId, device -> device.platform() == PushPlatform.IOS
            ? PushOutcome.DELIVERED
            : sendToAndroid(device, Map.of("type", "CALL_ENDED", "callId", callId.toString()), STOP_LIFETIME_SECONDS));
    }

    private Optional<CallDevice> signedInPhoneOf(UUID accountId) {
        return devices.findByAccountId(accountId).filter(this::isSignedIn);
    }

    private boolean isSignedIn(CallDevice device) {
        return sessions.currentSessionId(device.accountId(), device.app().user())
            .filter(device.sessionId()::equals)
            .isPresent();
    }

    private PushOutcome sendToAndroid(CallDevice device, Map<String, String> data, int lifetimeSeconds) {
        return androids.send(
            device.token(), device.platform(), new PushMessage("", "", data, lifetimeSeconds, PushAlertKind.SILENT));
    }

    private void push(UUID accountId, UUID callId, Function<CallDevice, PushOutcome> sending) {
        try {
            signedInPhoneOf(accountId).ifPresent(device -> {
                var outcome = sending.apply(device);
                LOG.info("call {} push to {} {}: {}", callId, device.platform(), accountId, outcome);
                if (outcome == PushOutcome.TOKEN_INVALID) {
                    devices.deleteByToken(device.token());
                }
            });
        } catch (RuntimeException failure) {
            LOG.warn("the push of call {} to {} failed", callId, accountId, failure);
        }
    }
}
