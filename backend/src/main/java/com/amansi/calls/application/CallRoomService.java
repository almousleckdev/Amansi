package com.amansi.calls.application;

import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.JoinKey;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class CallRoomService {

    private static final Logger log = LoggerFactory.getLogger(CallRoomService.class);
    private static final Duration LATE_ROOM = Duration.ofSeconds(10);

    private final CallService service;
    private final CallRepository calls;
    private final VoiceRooms rooms;
    private final CallProperties properties;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    CallRoomService(
            CallService service, CallRepository calls, VoiceRooms rooms, CallProperties properties, RateLimiter rateLimiter,
            Clock clock) {
        this.service = service;
        this.calls = calls;
        this.rooms = rooms;
        this.properties = properties;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    public AcceptedCall accept(CallParty actor, UUID callId) {
        var accepted = service.accept(actor, callId);
        if (accepted.outgoing() || !accepted.call().isJoinable() || !mayAskForAKey(actor, callId)) {
            return new AcceptedCall(accepted, null);
        }
        try {
            rooms.open(callId);
        } catch (ProviderUnavailableException failure) {
            log.warn("the room of call {} could not be opened: {}", callId, String.valueOf(failure.getCause()));
            var failed = service.failToConnect(actor, callId);
            closeWhenOver(failed, LATE_ROOM);
            return new AcceptedCall(failed, null);
        }
        var current = service.get(actor, callId);
        closeWhenOver(current, Duration.ZERO);
        return new AcceptedCall(
            current, current.call().isJoinable() ? rooms.joinKey(callId, actor.role()) : null);
    }

    public JoinKey joinKey(CallParty actor, UUID callId) {
        if (!mayAskForAKey(actor, callId)) {
            throw new RateLimitedException("too many attempts to join this call, please wait a moment");
        }
        if (!service.get(actor, callId).call().expire(clock.instant()).isJoinableBy(actor)) {
            throw new CallNotJoinableException();
        }
        try {
            rooms.open(callId);
        } catch (ProviderUnavailableException failure) {
            closeWhenOver(service.get(actor, callId), LATE_ROOM);
            throw failure;
        }
        var current = service.get(actor, callId);
        closeWhenOver(current, Duration.ZERO);
        if (!current.call().isJoinableBy(actor)) {
            throw new CallNotJoinableException();
        }
        return rooms.joinKey(callId, actor.role());
    }

    private void closeWhenOver(CallView view, Duration delay) {
        if (!view.call().isLive()) {
            calls.scheduleRoomClose(view.call().id(), clock.instant().plus(delay));
        }
    }

    private boolean mayAskForAKey(CallParty actor, UUID callId) {
        return rateLimiter.allowRequest(
            "calls:join:" + actor.role() + ":" + callId, properties.joinsAllowed(), properties.joinsWindow());
    }
}
