package com.amansi.calls.domain;

import com.amansi.chat.domain.CallOutcome;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public record VoiceCall(
    UUID id,
    UUID conversationId,
    String orderReference,
    CallParty caller,
    CallParty callee,
    UUID clientCallId,
    CallStatus status,
    @Nullable CallEndReason endReason,
    Instant createdAt,
    @Nullable Instant answeredAt,
    @Nullable Instant connectedAt,
    @Nullable Instant endedAt,
    @Nullable Instant deadlineAt,
    @Nullable Instant absentSince) {

    public VoiceCall {
        if (caller.role() == callee.role()) {
            throw new IllegalArgumentException("a call is between a customer and a rider");
        }
        if ((status == CallStatus.ENDED) != (endReason != null && endedAt != null && deadlineAt == null)) {
            throw new IllegalArgumentException("only an ended call has an end, and only a live call has a deadline");
        }
    }

    public static VoiceCall ring(
            UUID conversationId, String orderReference, CallParty caller, CallParty callee, UUID clientCallId, Instant now,
            CallLimits limits) {
        return new VoiceCall(
            UUID.randomUUID(), conversationId, orderReference, caller, callee, clientCallId, CallStatus.RINGING, null, now,
            null, null, null, now.plus(limits.ring()), null);
    }

    public VoiceCall accept(CallParty by, Instant now, CallLimits limits) {
        var current = expire(now);
        return current.status == CallStatus.RINGING && callee.equals(by)
            ? current.live(CallStatus.CONNECTING, now, null, now.plus(limits.connect()))
            : current;
    }

    public VoiceCall seen(RoomPresence presence, Instant now, CallLimits limits) {
        return switch (status) {
            case CONNECTING -> connectedBy(presence, now, limits);
            case CONNECTED -> expire(now).stillConnectedBy(presence, now, limits);
            case RINGING, ENDED -> expire(now);
        };
    }

    public VoiceCall failToConnect(Instant now) {
        return status == CallStatus.CONNECTING ? end(CallEndReason.FAILED, now) : expire(now);
    }

    public VoiceCall reject(CallParty by, Instant now) {
        var current = expire(now);
        return current.status == CallStatus.RINGING && callee.equals(by)
            ? current.ended(CallEndReason.REJECTED, now)
            : current;
    }

    public VoiceCall hangUp(CallParty by, Instant now) {
        if (!involves(by)) {
            return this;
        }
        if (status == CallStatus.RINGING) {
            return callee.equals(by) ? reject(by, now) : end(CallEndReason.CANCELLED, now);
        }
        return end(CallEndReason.HUNG_UP, now);
    }

    public VoiceCall end(CallEndReason reason, Instant now) {
        var current = expire(now);
        return current.isLive() ? current.ended(reason, now) : current;
    }

    public VoiceCall expire(Instant now) {
        if (deadlineAt == null || now.isBefore(deadlineAt)) {
            return this;
        }
        return ended(
            switch (status) {
                case RINGING -> CallEndReason.MISSED;
                case CONNECTING -> CallEndReason.FAILED;
                case CONNECTED, ENDED -> CallEndReason.TIME_LIMIT;
            },
            deadlineAt);
    }

    public boolean isLive() {
        return status != CallStatus.ENDED;
    }

    public boolean isJoinable() {
        return status == CallStatus.CONNECTING || status == CallStatus.CONNECTED;
    }

    public boolean isJoinableBy(CallParty party) {
        return isJoinable() || status == CallStatus.RINGING && caller.equals(party);
    }

    public boolean involves(CallParty party) {
        return caller.equals(party) || callee.equals(party);
    }

    public Optional<Duration> duration() {
        return connectedAt == null || endedAt == null
            ? Optional.empty()
            : Optional.of(Duration.between(connectedAt, endedAt));
    }

    public CallOutcome outcome() {
        if (isLive()) {
            throw new IllegalStateException("a live call has no outcome yet");
        }
        if (connectedAt != null) {
            return CallOutcome.ANSWERED;
        }
        if (endReason == CallEndReason.REJECTED) {
            return CallOutcome.REJECTED;
        }
        return answeredAt != null || endReason == CallEndReason.FAILED ? CallOutcome.FAILED : CallOutcome.MISSED;
    }

    private VoiceCall connectedBy(RoomPresence presence, Instant now, CallLimits limits) {
        var since = presence.bothSince().map(moment -> between(answeredAt, moment, now)).orElse(null);
        if (since == null || !since.isBefore(deadlineAt)) {
            return expire(now);
        }
        return live(CallStatus.CONNECTED, answeredAt, since, since.plus(limits.longest())).expire(now);
    }

    private VoiceCall stillConnectedBy(RoomPresence presence, Instant now, CallLimits limits) {
        if (!isLive()) {
            return this;
        }
        if (presence.both()) {
            return absentSince == null || now.isBefore(absentSince) ? this : absentFrom(null);
        }
        if (absentSince == null) {
            return absentFrom(now);
        }
        return now.isBefore(absentSince.plus(limits.absence())) ? this : ended(CallEndReason.CONNECTION_LOST, now);
    }

    private VoiceCall absentFrom(@Nullable Instant since) {
        return new VoiceCall(
            id, conversationId, orderReference, caller, callee, clientCallId, status, null, createdAt, answeredAt, connectedAt,
            null, deadlineAt, since);
    }

    private static Instant between(Instant earliest, Instant moment, Instant latest) {
        if (moment.isAfter(latest)) {
            return latest;
        }
        return moment.isBefore(earliest) ? earliest : moment;
    }

    private VoiceCall live(
            CallStatus next, @Nullable Instant answered, @Nullable Instant connected, Instant deadline) {
        return new VoiceCall(
            id, conversationId, orderReference, caller, callee, clientCallId, next, null, createdAt, answered, connected,
            null, deadline, null);
    }

    private VoiceCall ended(CallEndReason reason, Instant when) {
        var earliest = connectedAt == null ? createdAt : connectedAt;
        return new VoiceCall(
            id, conversationId, orderReference, caller, callee, clientCallId, CallStatus.ENDED, reason, createdAt,
            answeredAt, connectedAt, when.isBefore(earliest) ? earliest : when, null, null);
    }
}
