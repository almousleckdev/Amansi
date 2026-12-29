package com.amansi.calls.domain;

import com.amansi.chat.domain.CallOutcome;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class VoiceCallTests {

    private static final Instant T = Instant.parse("2026-12-28T12:00:00Z");
    private static final CallLimits LIMITS =
        new CallLimits(Duration.ofSeconds(45), Duration.ofSeconds(20), Duration.ofSeconds(180), Duration.ofSeconds(20));

    private final CallParty caller = new CallParty(CallRole.CUSTOMER, UUID.randomUUID());
    private final CallParty callee = new CallParty(CallRole.RIDER, UUID.randomUUID());
    private final VoiceCall ringing =
        VoiceCall.ring(UUID.randomUUID(), "AMS-1", caller, callee, UUID.randomUUID(), T, LIMITS);
    private final VoiceCall connecting = ringing.accept(callee, at(5), LIMITS);
    private final VoiceCall connected = connecting.seen(bothSince(10), at(10), LIMITS);

    private static RoomPresence bothSince(long seconds) {
        return new RoomPresence(at(seconds - 1), at(seconds));
    }

    private static RoomPresence onlyCustomer() {
        return new RoomPresence(at(1), null);
    }

    private static Instant at(long seconds) {
        return T.plusSeconds(seconds);
    }

    @Test
    void aCallRingsForFortyFiveSeconds() {
        assertThat(ringing.status()).isEqualTo(CallStatus.RINGING);
        assertThat(ringing.deadlineAt()).isEqualTo(at(45));
        assertThat(ringing.expire(at(44))).isSameAs(ringing);

        assertEnded(ringing.expire(at(45)), CallEndReason.MISSED, at(45));
    }

    @Test
    void acceptingTooLateIsAMissedCall() {
        assertEnded(ringing.accept(callee, at(46), LIMITS), CallEndReason.MISSED, at(45));
    }

    @Test
    void onlyTheCalleeCanAcceptOrReject() {
        assertThat(ringing.accept(caller, at(5), LIMITS)).isSameAs(ringing);
        assertThat(ringing.reject(caller, at(5))).isSameAs(ringing);

        assertEnded(ringing.reject(callee, at(5)), CallEndReason.REJECTED, at(5));
    }

    @Test
    void anAcceptedCallHasTwentySecondsToConnect() {
        assertThat(connecting.status()).isEqualTo(CallStatus.CONNECTING);
        assertThat(connecting.answeredAt()).isEqualTo(at(5));
        assertThat(connecting.deadlineAt()).isEqualTo(at(25));

        assertEnded(connecting.expire(at(26)), CallEndReason.FAILED, at(25));
    }

    @Test
    void aConnectedCallEndsAfterExactlyThreeMinutes() {
        assertThat(connected.status()).isEqualTo(CallStatus.CONNECTED);
        assertThat(connected.deadlineAt()).isEqualTo(at(190));

        var ended = connected.expire(at(193));

        assertEnded(ended, CallEndReason.TIME_LIMIT, at(190));
        assertThat(ended.duration()).contains(Duration.ofSeconds(180));
    }

    @Test
    void hangingUpAfterTheLimitDoesNotLengthenTheCall() {
        assertEnded(connected.hangUp(caller, at(192)), CallEndReason.TIME_LIMIT, at(190));
    }

    @Test
    void hangingUpWhileRingingDependsOnWhoDoesIt() {
        assertEnded(ringing.hangUp(caller, at(3)), CallEndReason.CANCELLED, at(3));
        assertEnded(ringing.hangUp(callee, at(3)), CallEndReason.REJECTED, at(3));
    }

    @Test
    void hangingUpLaterIsAHangUp() {
        assertEnded(connecting.hangUp(caller, at(7)), CallEndReason.HUNG_UP, at(7));
        assertEnded(connected.hangUp(callee, at(70)), CallEndReason.HUNG_UP, at(70));
        assertThat(connected.hangUp(callee, at(70)).duration()).contains(Duration.ofSeconds(60));
    }

    @Test
    void aStrangerCannotHangUp() {
        var stranger = new CallParty(CallRole.CUSTOMER, UUID.randomUUID());

        assertThat(connected.hangUp(stranger, at(70))).isSameAs(connected);
        assertThat(connected.involves(stranger)).isFalse();
        assertThat(connected.involves(caller)).isTrue();
        assertThat(connected.involves(callee)).isTrue();
    }

    @Test
    void repeatingAnActionChangesNothing() {
        assertThat(connecting.accept(callee, at(6), LIMITS)).isSameAs(connecting);
        assertThat(connected.seen(bothSince(10), at(11), LIMITS)).isSameAs(connected);
        var ended = connected.hangUp(caller, at(70));
        assertThat(ended.hangUp(callee, at(71))).isSameAs(ended);
    }

    @Test
    void anEndedCallNeverComesBack() {
        var ended = ringing.end(CallEndReason.ORDER_ENDED, at(8));

        assertEnded(ended, CallEndReason.ORDER_ENDED, at(8));
        assertThat(ended.isLive()).isFalse();
        assertThat(ended.accept(callee, at(9), LIMITS)).isSameAs(ended);
        assertThat(ended.seen(bothSince(9), at(9), LIMITS)).isSameAs(ended);
        assertThat(ended.reject(callee, at(9))).isSameAs(ended);
        assertThat(ended.expire(at(500))).isSameAs(ended);
        assertThat(ended.end(CallEndReason.FAILED, at(9))).isSameAs(ended);
    }

    @Test
    void connectedBeforeAcceptedIsIgnored() {
        assertThat(ringing.seen(bothSince(3), at(3), LIMITS)).isSameAs(ringing);
    }

    @Test
    void theOutcomeTellsWhatHappened() {
        assertThat(connected.hangUp(caller, at(70)).outcome()).isEqualTo(CallOutcome.ANSWERED);
        assertThat(connected.end(CallEndReason.CONNECTION_LOST, at(70)).outcome()).isEqualTo(CallOutcome.ANSWERED);
        assertThat(ringing.reject(callee, at(3)).outcome()).isEqualTo(CallOutcome.REJECTED);
        assertThat(ringing.end(CallEndReason.FAILED, at(3)).outcome()).isEqualTo(CallOutcome.FAILED);
        assertThat(connecting.hangUp(caller, at(7)).outcome()).isEqualTo(CallOutcome.FAILED);
        assertThat(ringing.hangUp(caller, at(3)).outcome()).isEqualTo(CallOutcome.MISSED);
        assertThat(ringing.expire(at(45)).outcome()).isEqualTo(CallOutcome.MISSED);
        assertThat(ringing.end(CallEndReason.ORDER_ENDED, at(3)).outcome()).isEqualTo(CallOutcome.MISSED);
        assertThatThrownBy(ringing::outcome).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void aCallNeedsTwoDifferentSides() {
        var otherCustomer = new CallParty(CallRole.CUSTOMER, UUID.randomUUID());

        assertThatThrownBy(() ->
            VoiceCall.ring(UUID.randomUUID(), "AMS-1", caller, otherCustomer, UUID.randomUUID(), T, LIMITS))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aServerWhoseClockIsBehindNeverRecordsANegativeCall() {
        var ended = connected.hangUp(caller, at(9));

        assertThat(ended.duration()).contains(Duration.ZERO);
        assertEnded(ringing.hangUp(caller, at(-1)), CallEndReason.CANCELLED, at(0));
    }

    @Test
    void aLateDiscoveryKeepsTheRealConnectionMoment() {
        var found = connecting.seen(bothSince(12), at(26), LIMITS);

        assertThat(found.status()).isEqualTo(CallStatus.CONNECTED);
        assertThat(found.connectedAt()).isEqualTo(at(12));
        assertThat(found.deadlineAt()).isEqualTo(at(192));
        assertEnded(connecting.seen(bothSince(25), at(27), LIMITS), CallEndReason.FAILED, at(25));
        assertEnded(connecting.seen(onlyCustomer(), at(26), LIMITS), CallEndReason.FAILED, at(25));
        assertEnded(connecting.seen(bothSince(12), at(200), LIMITS), CallEndReason.TIME_LIMIT, at(192));
    }

    @Test
    void aClockAheadOrBehindNeverShortensOrLengthensTheLimit() {
        assertThat(connecting.seen(bothSince(60), at(8), LIMITS).connectedAt()).isEqualTo(at(8));
        assertThat(connecting.seen(bothSince(-60), at(8), LIMITS).connectedAt()).isEqualTo(at(5));
    }

    @Test
    void aShortAbsenceIsForgivenAndALongOneEndsTheCall() {
        var absent = connected.seen(onlyCustomer(), at(30), LIMITS);
        assertThat(absent.status()).isEqualTo(CallStatus.CONNECTED);
        assertThat(absent.absentSince()).isEqualTo(at(30));
        assertThat(absent.seen(onlyCustomer(), at(49), LIMITS)).isSameAs(absent);

        assertThat(absent.seen(bothSince(40), at(40), LIMITS).absentSince()).isNull();
        assertEnded(absent.seen(onlyCustomer(), at(50), LIMITS), CallEndReason.CONNECTION_LOST, at(50));
        assertEnded(absent.seen(RoomPresence.nobody(), at(50), LIMITS), CallEndReason.CONNECTION_LOST, at(50));
    }

    @Test
    void anOldAnswerNeverHidesSomebodyWhoLeftLater() {
        var absent = connected.seen(onlyCustomer(), at(30), LIMITS);

        assertThat(absent.seen(bothSince(10), at(29), LIMITS).absentSince()).isEqualTo(at(30));
    }

    @Test
    void theCallerMayWaitInTheRoomWhileItRings() {
        assertThat(ringing.isJoinableBy(caller)).isTrue();
        assertThat(ringing.isJoinableBy(callee)).isFalse();
        assertThat(connecting.isJoinableBy(callee)).isTrue();
        assertThat(ringing.hangUp(caller, at(3)).isJoinableBy(caller)).isFalse();
    }

    @Test
    void bothMayJoinOnlyAnAnsweredCallThatIsNotOver() {
        assertThat(ringing.isJoinable()).isFalse();
        assertThat(connecting.isJoinable()).isTrue();
        assertThat(connected.isJoinable()).isTrue();
        assertThat(connected.hangUp(caller, at(20)).isJoinable()).isFalse();
    }

    private static void assertEnded(VoiceCall call, CallEndReason reason, Instant when) {
        assertThat(call.status()).isEqualTo(CallStatus.ENDED);
        assertThat(call.endReason()).isEqualTo(reason);
        assertThat(call.endedAt()).isEqualTo(when);
        assertThat(call.deadlineAt()).isNull();
    }
}
