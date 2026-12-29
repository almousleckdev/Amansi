package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.CallApp;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.IphoneCallPush;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.RecordingPushSender;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(OutputCaptureExtension.class)
class CallPushServiceTests {

    private static final Instant NOW = Instant.parse("2026-12-28T12:00:00Z");

    private final CallDeviceRepository devices = mock(CallDeviceRepository.class);
    private final IphoneCallPush iphones = mock(IphoneCallPush.class);
    private final RecordingPushSender androids = new RecordingPushSender();
    private final TokenService sessions = mock(TokenService.class);
    private final CallPushService service =
        new CallPushService(devices, iphones, androids, sessions, Clock.fixed(NOW, ZoneOffset.UTC));
    private final UUID account = UUID.randomUUID();
    private final UUID callId = UUID.randomUUID();

    @Test
    void anAndroidPhoneGetsAShortLivedMessageWithOnlyIds() {
        has(PushPlatform.ANDROID);

        service.ring(account, callId, NOW.plusSeconds(45));

        assertThat(androids.sent()).singleElement().satisfies(sent -> {
            assertThat(sent.message().kind()).isEqualTo(PushAlertKind.SILENT);
            assertThat(sent.message().timeToLiveSeconds()).isEqualTo(45);
            assertThat(sent.message().data()).isEqualTo(Map.of(
                "type", "INCOMING_CALL", "callId", callId.toString(), "expiresAt", "2026-12-28T12:00:45Z"));
        });
    }

    @Test
    void anAndroidPhoneIsToldToStopButAnIphoneIsNot() {
        has(PushPlatform.ANDROID);
        service.stopRinging(account, callId);
        assertThat(androids.sent()).singleElement().satisfies(sent -> assertThat(sent.message().data())
            .isEqualTo(Map.of("type", "CALL_ENDED", "callId", callId.toString())));

        androids.reset();
        has(PushPlatform.IOS);
        service.stopRinging(account, callId);
        assertThat(androids.sent()).isEmpty();
        verify(iphones, never()).ring(any(), any(), any());
    }

    @Test
    void anIphoneRingsThroughApple() {
        var iphone = has(PushPlatform.IOS);

        service.ring(account, callId, NOW.plusSeconds(45));

        verify(iphones).ring(iphone, callId, NOW.plusSeconds(45));
        assertThat(androids.sent()).isEmpty();
    }

    @Test
    void onlyAKnownPhoneCanRingAndAnIphoneNeedsTheAppleSettings() {
        when(devices.findByAccountId(account)).thenReturn(Optional.empty());
        assertThat(service.canRing(account)).isFalse();

        has(PushPlatform.ANDROID);
        assertThat(service.canRing(account)).isTrue();

        has(PushPlatform.IOS);
        when(iphones.isConfigured()).thenReturn(false);
        assertThat(service.canRing(account)).isFalse();
        when(iphones.isConfigured()).thenReturn(true);
        assertThat(service.canRing(account)).isTrue();
    }

    @Test
    void theLogSaysWhyAPhoneCannotRingWithoutItsToken(CapturedOutput output) {
        when(devices.findByAccountId(account)).thenReturn(Optional.empty());
        service.canRing(account);
        assertThat(output).contains("no phone is registered");

        var iphone = has(PushPlatform.IOS);
        service.canRing(account);
        assertThat(output).contains("Apple push settings are missing");

        when(sessions.currentSessionId(account, ActorType.CUSTOMER)).thenReturn(Optional.of("session-2"));
        service.canRing(account);
        assertThat(output).contains("earlier sign-in").doesNotContain(iphone.token());
    }

    @Test
    void aDeadPhoneIsForgottenAndAFailureIsNot() {
        var iphone = has(PushPlatform.IOS);
        when(iphones.ring(any(), any(), any())).thenReturn(PushOutcome.FAILED);
        service.ring(account, callId, NOW.plusSeconds(45));
        verify(devices, never()).deleteByToken(any());

        when(iphones.ring(any(), any(), any())).thenReturn(PushOutcome.TOKEN_INVALID);
        service.ring(account, callId, NOW.plusSeconds(45));
        verify(devices).deleteByToken(iphone.token());
    }

    @Test
    void aBrokenPushNeverBreaksTheCall() {
        has(PushPlatform.ANDROID);
        androids.failWith(new IllegalStateException("firebase is down"));

        assertThatCode(() -> service.ring(account, callId, NOW.plusSeconds(45))).doesNotThrowAnyException();
        assertThatCode(() -> service.stopRinging(account, callId)).doesNotThrowAnyException();
    }

    @Test
    void aPhoneOfAnOlderSignInNeitherCountsNorRings() {
        has(PushPlatform.ANDROID);
        when(sessions.currentSessionId(account, ActorType.CUSTOMER)).thenReturn(Optional.of("session-2"));

        assertThat(service.canRing(account)).isFalse();
        service.ring(account, callId, NOW.plusSeconds(45));

        assertThat(androids.sent()).isEmpty();
    }

    private CallDevice has(PushPlatform platform) {
        var device = new CallDevice(
            account, CallApp.CUSTOMER, platform, "ab".repeat(32),
            platform == PushPlatform.IOS ? ApplePushEnvironment.PRODUCTION : null, "session-1", NOW);
        when(sessions.currentSessionId(account, ActorType.CUSTOMER)).thenReturn(Optional.of("session-1"));
        when(devices.findByAccountId(account)).thenReturn(Optional.of(device));
        return device;
    }
}
