package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.testsupport.SentPush;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallRingingIntegrationTests extends CallTestBase {

    @BeforeEach
    void collectTheOrder() {
        pickUp();
        pushes.reset();
    }

    @Test
    void theOtherPhoneRingsAndLearnsOnlyWhichCallItIs() throws Exception {
        var callId = startedBy(customer);

        await(() -> pushesOf(callId).size() == 1);

        var ring = pushesOf(callId).get(0);
        assertThat(ring.token()).isEqualTo(phoneOf(riderId));
        assertThat(ring.message().data()).containsOnlyKeys("type", "callId", "expiresAt").containsEntry("type", "INCOMING_CALL");
        assertThat(ring.message().title()).isEmpty();
        assertThat(ring.message().body()).isEmpty();
        assertThat(ring.message().timeToLiveSeconds()).isBetween(40, 45);
    }

    @Test
    void theRiderCallingRingsTheCustomer() throws Exception {
        var callId = startedBy(rider);

        await(() -> pushesOf(callId).size() == 1);

        assertThat(pushesOf(callId).get(0).token()).isEqualTo(phoneOf(customerId));
    }

    @Test
    void repeatingTheSameRequestDoesNotRingTwice() throws Exception {
        var clientCallId = UUID.randomUUID();
        var callId = UUID.fromString(read(startAs(customer, clientCallId)).get("id").asText());
        startAs(customer, clientCallId).andExpect(status().isOk());

        await(() -> !pushesOf(callId).isEmpty());
        settle();

        assertThat(pushesOf(callId)).hasSize(1);
    }

    @Test
    void aCancelledOrMissedCallStopsRinging() throws Exception {
        var cancelled = startedBy(customer);
        act(customer, cancelled, "hang-up");
        await(() -> typesOf(cancelled).contains("CALL_ENDED"));
        assertThat(pushesOf(cancelled)).allMatch(push -> push.token().equals(phoneOf(riderId)));

        var missed = startedBy(customer);
        await(() -> typesOf(missed).contains("INCOMING_CALL"));
        letPass(missed, Duration.ofSeconds(46));
        act(customer, missed, "hang-up");
        await(() -> typesOf(missed).contains("CALL_ENDED"));
    }

    @Test
    void anAnsweredOrRejectedCallNeedsNoStopMessage() throws Exception {
        var answered = startedBy(customer);
        act(rider, answered, "accept");
        act(customer, answered, "hang-up");
        var rejected = startedBy(customer);
        act(rider, rejected, "reject");
        settle();

        assertThat(typesOf(answered)).doesNotContain("CALL_ENDED");
        assertThat(typesOf(rejected)).doesNotContain("CALL_ENDED");
    }

    @Test
    void somebodyWhosePhoneCannotRingIsNotCalled() throws Exception {
        mockMvc.perform(delete("/api/v1/driver/devices/call-token").header("Authorization", rider))
            .andExpect(status().isNoContent());

        for (var attempt = 0; attempt < 6; attempt++) {
            startAs(customer, UUID.randomUUID()).andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("CALL_NOT_SUPPORTED"));
        }

        assertThat(jdbc.queryForObject(
            "select count(*) from calls.voice_call where conversation_id = ?", Long.class, conversation)).isZero();
        startAs(rider, UUID.randomUUID()).andExpect(status().isCreated());
    }

    @Test
    void anIphoneRingsThroughAppleAndIsNeverSentAStopMessage() throws Exception {
        var token = "cd".repeat(16) + riderId.toString().replace("-", "");
        mockMvc.perform(put("/api/v1/driver/devices/call-token").header("Authorization", rider)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"platform\":\"IOS\",\"token\":\"%s\",\"environment\":\"PRODUCTION\"}".formatted(token)))
            .andExpect(status().isNoContent());

        var callId = startedBy(customer);
        await(() -> iphones.rungFor(callId) == 1);
        act(customer, callId, "hang-up");
        settle();

        assertThat(iphones.rungFor(callId)).isEqualTo(1);
        assertThat(pushesOf(callId)).isEmpty();
    }

    @Test
    void aBrokenPushDoesNotBreakTheCall() throws Exception {
        pushes.failWith(new IllegalStateException("firebase is down"));

        var callId = startedBy(customer);

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CONNECTING"));
    }

    @Test
    void aPhoneThatNoLongerExistsIsForgotten() throws Exception {
        pushes.answerWith(PushOutcome.TOKEN_INVALID);
        var callId = startedBy(customer);
        await(() -> !pushesOf(callId).isEmpty());
        act(customer, callId, "hang-up");
        settle();

        startAs(customer, UUID.randomUUID()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CALL_NOT_SUPPORTED"));
    }

    @Test
    void theAppsLearnWhetherCallsAreAvailable() throws Exception {
        view(customer, "availability").andExpect(status().isOk()).andExpect(jsonPath("$.available").value(true))
            .andExpect(jsonPath("$.topic").value("/topic/calls.party.CUSTOMER." + customerId));
        view(rider, "availability").andExpect(jsonPath("$.topic").value("/topic/calls.party.RIDER." + riderId));

        rooms.withoutSettings();
        view(customer, "availability").andExpect(jsonPath("$.available").value(false));
    }

    @Test
    void callChangesAreNeverStoredToBeSentAgainLater() throws Exception {
        var callId = startedBy(customer);
        act(customer, callId, "hang-up");
        settle();

        assertThat(jdbc.queryForObject(
            "select count(*) from event_publication where serialized_event like ? or listener_id like '%CallAnnouncer%'",
            Long.class, "%" + callId + "%")).isZero();
    }

    @Test
    void aPhoneWhoseSignInWasReplacedDoesNotRing() throws Exception {
        tokenService.issueTokenPair(riderId, ActorType.DRIVER);

        startAs(customer, UUID.randomUUID()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CALL_NOT_SUPPORTED"));
    }

    @Test
    void aSignedOutPhoneDoesNotRing() throws Exception {
        tokenService.revokeSessions(riderId, ActorType.DRIVER);

        startAs(customer, UUID.randomUUID()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CALL_NOT_SUPPORTED"));
    }

    private List<SentPush> pushesOf(UUID callId) {
        return pushes.sent().stream().filter(push -> callId.toString().equals(push.message().data().get("callId"))).toList();
    }

    private List<String> typesOf(UUID callId) {
        return pushesOf(callId).stream().map(push -> push.message().data().get("type")).toList();
    }

    private static void settle() throws InterruptedException {
        Thread.sleep(500);
    }
}
