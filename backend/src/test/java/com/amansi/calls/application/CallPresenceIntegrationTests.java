package com.amansi.calls.application;

import com.amansi.calls.CallTestBase;
import com.amansi.calls.domain.CallRole;
import org.assertj.core.api.Assertions;
import org.assertj.core.data.TemporalUnitOffset;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallPresenceIntegrationTests extends CallTestBase {

    @Autowired CallRoomJob roomJob;
    @Autowired CallTimeoutJob timeoutJob;

    @BeforeEach
    void collectTheOrder() {
        pickUp();
    }

    @Test
    void theCallConnectsOnlyWhenBothAreThere() throws Exception {
        var callId = acceptedCall();
        rooms.arrive(callId, CallRole.CUSTOMER, Instant.now());
        presence.refresh(callId);
        assertThat(statusOf(callId)).isEqualTo("CONNECTING");

        rooms.arrive(callId, CallRole.RIDER, Instant.now());
        presence.refresh(callId);

        assertThat(statusOf(callId)).isEqualTo("CONNECTED");
    }

    @Test
    void aLostEventStillConnectsTheCallFromTheRealMoment() throws Exception {
        var callId = acceptedCall();
        letPass(callId, Duration.ofSeconds(21));
        var joined = Instant.now().minusSeconds(15);
        rooms.arrive(callId, CallRole.CUSTOMER, joined.minusSeconds(1));
        rooms.arrive(callId, CallRole.RIDER, joined);

        timeoutJob.runOnce();
        roomJob.runOnce();

        assertThat(statusOf(callId)).isEqualTo("CONNECTED");
        var call = read(view(customer, callId.toString()));
        assertThat(Instant.parse(call.get("connectedAt").asText())).isCloseTo(joined, within(1));
        assertThat(Instant.parse(call.get("deadlineAt").asText())).isCloseTo(joined.plusSeconds(180), within(1));
    }

    @Test
    void aCallThatNeverConnectsFailsAfterTwentySeconds() throws Exception {
        var callId = acceptedCall();
        rooms.arrive(callId, CallRole.RIDER, Instant.now());
        letPass(callId, Duration.ofSeconds(21));

        roomJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("FAILED"));
    }

    @Test
    void whenLiveKitIsDownAConnectingCallFails() throws Exception {
        var callId = acceptedCall();
        letPass(callId, Duration.ofSeconds(21));
        rooms.goDown();

        roomJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("FAILED"));
        view(rider, "active").andExpect(status().isNoContent());
    }

    @Test
    void aTunnelOfTenSecondsDoesNotEndTheCall() throws Exception {
        var callId = connectedCall();
        rooms.leave(callId, CallRole.RIDER);
        presence.refresh(callId);
        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("CONNECTED"))
            .andExpect(jsonPath("$.reconnecting").value(true));

        letPass(callId, Duration.ofSeconds(10));
        roomJob.runOnce();
        rooms.arrive(callId, CallRole.RIDER, Instant.now());
        presence.refresh(callId);
        letPass(callId, Duration.ofSeconds(15));
        roomJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("CONNECTED"))
            .andExpect(jsonPath("$.reconnecting").value(false));
    }

    @Test
    void aLostReturnEventDoesNotEndTheCall() throws Exception {
        var callId = connectedCall();
        rooms.leave(callId, CallRole.RIDER);
        presence.refresh(callId);
        rooms.arrive(callId, CallRole.RIDER, Instant.now());
        letPass(callId, Duration.ofSeconds(21));

        roomJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("CONNECTED"))
            .andExpect(jsonPath("$.reconnecting").value(false));
    }

    @Test
    void twentySecondsAloneEndTheCall() throws Exception {
        var callId = connectedCall();
        rooms.leave(callId, CallRole.RIDER);
        presence.refresh(callId);
        letPass(callId, Duration.ofSeconds(21));

        roomJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("CONNECTION_LOST"));
        assertThat(history(customer).get(0).get("callOutcome").asText()).isEqualTo("ANSWERED");
    }

    @Test
    void everyEndClosesTheRoom() throws Exception {
        var hungUp = connectedCall();
        act(customer, hungUp, "hang-up");
        roomJob.runOnce();
        assertThat(rooms.wasClosed(hungUp)).isTrue();

        var tooLong = connectedCall();
        letPass(tooLong, Duration.ofSeconds(181));
        timeoutJob.runOnce();
        roomJob.runOnce();
        assertThat(rooms.wasClosed(tooLong)).isTrue();

        var delivered = connectedCall();
        deliverWithTheRightCode();
        await(() -> statusOf(delivered).equals("ENDED"));
        roomJob.runOnce();
        assertThat(rooms.wasClosed(delivered)).isTrue();
        assertThat(roomsWaiting()).isZero();
    }

    @Test
    void theRoomWhereTheCallerWaitedIsClosedToo() throws Exception {
        var callId = startedBy(customer);
        act(customer, callId, "join-key");
        act(customer, callId, "hang-up");

        roomJob.runOnce();

        assertThat(rooms.wasClosed(callId)).isTrue();
    }

    @Test
    void whenLiveKitIsDownPeopleAreFreeAndTheRoomIsClosedLater() throws Exception {
        var callId = connectedCall();
        rooms.goDown();
        act(customer, callId, "hang-up").andExpect(jsonPath("$.status").value("ENDED"));
        roomJob.runOnce();
        view(customer, "active").andExpect(status().isNoContent());
        assertThat(roomsWaiting()).isEqualTo(1);

        rooms.comeBack();
        roomJob.runOnce();
        assertThat(rooms.wasClosed(callId)).isFalse();
        jdbc.update("update calls.voice_call set room_close_due_at = room_close_due_at - interval '6 seconds' where id = ?", callId);
        roomJob.runOnce();

        assertThat(rooms.wasClosed(callId)).isTrue();
        assertThat(roomsWaiting()).isZero();
    }

    @Test
    void whenLiveKitIsDownTheThreeMinuteCutStillHappens() throws Exception {
        var callId = connectedCall();
        letPass(callId, Duration.ofSeconds(181));
        rooms.goDown();

        timeoutJob.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("TIME_LIMIT"));
    }

    private UUID acceptedCall() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept").andExpect(jsonPath("$.status").value("CONNECTING"));
        return callId;
    }

    private long roomsWaiting() {
        return jdbc.queryForObject(
            "select count(*) from calls.voice_call where conversation_id = ? and room_close_due_at is not null", Long.class,
            conversation);
    }

    private static TemporalUnitOffset within(long seconds) {
        return Assertions.within(seconds, ChronoUnit.SECONDS);
    }
}
