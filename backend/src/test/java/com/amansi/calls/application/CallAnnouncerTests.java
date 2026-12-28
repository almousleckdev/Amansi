package com.amansi.calls.application;

import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallEventPublisher;
import com.amansi.calls.domain.CallLimits;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.CallRinger;
import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.platform.transaction.AfterCommit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertTimeoutPreemptively;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CallAnnouncerTests {

    private static final Instant NOW = Instant.parse("2026-12-28T12:00:00Z");
    private static final CallLimits LIMITS = new CallLimits(
        Duration.ofSeconds(45), Duration.ofSeconds(20), Duration.ofSeconds(180), Duration.ofSeconds(20));

    private final CallRepository calls = mock(CallRepository.class);
    private final CallRinger ringer = mock(CallRinger.class);
    private final CallEventPublisher publisher = mock(CallEventPublisher.class);
    private final CallAnnouncer announcer =
        new CallAnnouncer(calls, ringer, publisher, new AfterCommit(), Clock.fixed(NOW, ZoneOffset.UTC));
    private final VoiceCall ringing = VoiceCall.ring(
        UUID.randomUUID(), "AMS-1", new CallParty(CallRole.CUSTOMER, UUID.randomUUID()),
        new CallParty(CallRole.RIDER, UUID.randomUUID()), UUID.randomUUID(), NOW, LIMITS);

    @AfterEach
    void close() {
        announcer.close();
    }

    @Test
    void aCallThatIsAlreadyOverDoesNotRing() {
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing.end(CallEndReason.CANCELLED, NOW)));

        announcer.started(ringing);
        announcer.close();

        verify(ringer, never()).ring(any());
    }

    @Test
    void aSlowPushDoesNotHoldUpWhoeverChangedTheCall() throws Exception {
        var release = new CountDownLatch(1);
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing));
        doAnswer(push -> release.await(10, TimeUnit.SECONDS)).when(ringer).ring(any());

        var before = System.nanoTime();
        announcer.started(ringing);
        var waited = Duration.ofNanos(System.nanoTime() - before);

        verify(ringer, timeout(3000)).ring(ringing);
        assertThat(waited).isLessThan(Duration.ofSeconds(3));
        release.countDown();
    }

    @Test
    void whenTheLiveConnectionFailsThePhoneStillRings() {
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing));
        doThrow(new IllegalStateException("redis is down")).when(publisher).changed(any());

        announcer.started(ringing);

        verify(ringer, timeout(3000)).ring(ringing);
    }

    @Test
    void aSlowLiveConnectionHoldsUpNeitherTheCallNorTheRinging() {
        var release = new CountDownLatch(1);
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing));
        doAnswer(update -> release.await(10, TimeUnit.SECONDS)).when(publisher).changed(any());

        var before = System.nanoTime();
        announcer.started(ringing);
        var waited = Duration.ofNanos(System.nanoTime() - before);

        verify(ringer, timeout(3000)).ring(ringing);
        assertThat(waited).isLessThan(Duration.ofSeconds(3));
        release.countDown();
    }

    @Test
    void liveUpdatesKeepTheirOrder() {
        var ended = ringing.end(CallEndReason.CANCELLED, NOW);
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ended));

        announcer.started(ringing);
        announcer.changed(ended);

        var order = inOrder(publisher);
        order.verify(publisher, timeout(3000)).changed(ringing);
        order.verify(publisher, timeout(3000)).changed(ended);
    }

    @Test
    void aCallThatEndsWhileThePushIsOnItsWayIsStoppedAfterwards() {
        var cancelled = ringing.end(CallEndReason.CANCELLED, NOW);
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing), Optional.of(cancelled));

        announcer.started(ringing);

        var order = inOrder(ringer);
        order.verify(ringer, timeout(3000)).ring(ringing);
        order.verify(ringer, timeout(3000)).stopRinging(cancelled);
    }

    @Test
    void aPushThatHangsDoesNotKeepTheBackendFromStopping() {
        when(calls.findById(ringing.id())).thenReturn(Optional.of(ringing));
        doAnswer(push -> new CountDownLatch(1).await(60, TimeUnit.SECONDS)).when(ringer).ring(any());
        announcer.started(ringing);
        verify(ringer, timeout(3000)).ring(ringing);

        assertTimeoutPreemptively(Duration.ofSeconds(5), () -> announcer.close(Duration.ofMillis(200)));
    }
}
