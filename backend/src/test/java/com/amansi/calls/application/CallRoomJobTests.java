package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.RoomToClose;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(OutputCaptureExtension.class)
class CallRoomJobTests {

    private final CallRepository calls = mock(CallRepository.class);
    private final CallPresenceService presence = mock(CallPresenceService.class);
    private final CallExpiryService expiry = mock(CallExpiryService.class);
    private final VoiceRooms rooms = mock(VoiceRooms.class);
    private final CallRoomJob job = new CallRoomJob(
        calls, presence, expiry, rooms,
        new CallProperties(true, Duration.ofSeconds(45), Duration.ofSeconds(20), Duration.ofSeconds(180),
            Duration.ofSeconds(20), 5, Duration.ofMinutes(10), 10, Duration.ofMinutes(1)),
        Clock.fixed(Instant.EPOCH, ZoneOffset.UTC));

    @BeforeEach
    void liveKitIsConfigured() {
        when(rooms.isAvailable()).thenReturn(true);
    }

    @Test
    void oneFailedAnswerNeverEndsAnotherCall() {
        var failing = UUID.randomUUID();
        var healthy = UUID.randomUUID();
        when(calls.idsToCheck(any(), any(), anyInt())).thenReturn(List.of(failing, healthy));
        doThrow(new ProviderUnavailableException("slow")).when(presence).refresh(failing);

        job.runOnce();

        verify(expiry).expire(failing);
        verify(presence).refresh(healthy);
        verify(expiry, never()).expire(healthy);
    }

    @Test
    void afterThreeFailuresInARowLiveKitIsNotAskedAgainInThisRun() {
        var waiting = Stream.generate(UUID::randomUUID).limit(10).toList();
        when(calls.idsToCheck(any(), any(), anyInt())).thenReturn(waiting);
        doThrow(new ProviderUnavailableException("down")).when(presence).refresh(any());

        job.runOnce();

        verify(presence, times(3)).refresh(any());
        waiting.forEach(callId -> verify(expiry).expire(callId));
    }

    @Test
    void withoutSettingsNoRoomIsClosedAndNothingIsLogged(CapturedOutput output) {
        when(rooms.isAvailable()).thenReturn(false);
        when(calls.roomsToClose(any(), anyInt())).thenReturn(List.of(new RoomToClose(UUID.randomUUID(), Instant.EPOCH)));

        job.runOnce();

        verify(rooms, never()).close(any());
        assertThat(output).doesNotContain("could not be closed");
    }

    @Test
    void aRoomThatCannotBeClosedIsLoggedInOneLine(CapturedOutput output) {
        when(calls.roomsToClose(any(), anyInt())).thenReturn(List.of(new RoomToClose(UUID.randomUUID(), Instant.EPOCH)));
        doThrow(new ProviderUnavailableException("down", new IllegalStateException("401 Unauthorized"))).when(rooms).close(any());

        job.runOnce();

        assertThat(output).contains("could not be closed").contains("401 Unauthorized").doesNotContain("\tat ");
    }
}
