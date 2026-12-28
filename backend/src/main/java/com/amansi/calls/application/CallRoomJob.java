package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Component
class CallRoomJob {

    private static final Logger log = LoggerFactory.getLogger(CallRoomJob.class);
    private static final int BATCH = 100;
    private static final int FAILURES_BEFORE_GIVING_UP = 3;
    private static final Duration NEXT_ATTEMPT = Duration.ofSeconds(5);

    private final CallRepository calls;
    private final CallPresenceService presence;
    private final CallExpiryService expiry;
    private final VoiceRooms rooms;
    private final CallProperties properties;
    private final Clock clock;

    CallRoomJob(
            CallRepository calls, CallPresenceService presence, CallExpiryService expiry, VoiceRooms rooms,
            CallProperties properties, Clock clock) {
        this.calls = calls;
        this.presence = presence;
        this.expiry = expiry;
        this.rooms = rooms;
        this.properties = properties;
        this.clock = clock;
    }

    @Scheduled(scheduler = "callScheduler", fixedDelayString = "${amansi.calls.scan-interval:PT1S}")
    void runOnce() {
        checkCalls();
        closeRooms();
    }

    private void checkCalls() {
        var now = clock.instant();
        var failuresInARow = 0;
        for (var callId : calls.idsToCheck(now, now.minus(properties.absence()), BATCH)) {
            try {
                if (failuresInARow < FAILURES_BEFORE_GIVING_UP && refreshed(callId)) {
                    failuresInARow = 0;
                } else {
                    failuresInARow++;
                    expiry.expire(callId);
                }
            } catch (RuntimeException exception) {
                log.warn("checking call {} failed", callId, exception);
            }
        }
    }

    private boolean refreshed(UUID callId) {
        try {
            presence.refresh(callId);
            return true;
        } catch (ProviderUnavailableException failure) {
            log.warn("the people in call {} could not be checked: {}", callId, String.valueOf(failure.getCause()));
            return false;
        }
    }

    private void closeRooms() {
        if (!rooms.isAvailable()) {
            return;
        }
        for (var room : calls.roomsToClose(clock.instant(), BATCH)) {
            try {
                rooms.close(room.callId());
                calls.roomClosed(room);
            } catch (ProviderUnavailableException failure) {
                log.warn("the room of call {} could not be closed yet: {}", room.callId(), String.valueOf(failure.getCause()));
                calls.scheduleRoomClose(room.callId(), clock.instant().plus(NEXT_ATTEMPT));
                return;
            }
        }
    }
}
