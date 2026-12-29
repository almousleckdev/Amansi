package com.amansi.calls.application;

import com.amansi.calls.CallTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallJoinIntegrationTests extends CallTestBase {

    @Autowired TransactionTemplate transaction;
    @Autowired CallRoomJob roomJob;

    @BeforeEach
    void collectTheOrder() {
        pickUp();
    }

    @Test
    void bothPeopleGetAKeyOnceTheCallIsAccepted() throws Exception {
        var callId = startedBy(customer);

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CONNECTING"))
            .andExpect(jsonPath("$.joinKey.url").value("wss://fake"))
            .andExpect(jsonPath("$.joinKey.token").value("key-for-RIDER-" + callId))
            .andExpect(jsonPath("$.joinKey.expiresAt").isNotEmpty());

        assertThat(rooms.isOpen(callId)).isTrue();
        act(customer, callId, "join-key").andExpect(status().isOk())
            .andExpect(jsonPath("$.token").value("key-for-CUSTOMER-" + callId));
    }

    @Test
    void withoutLiveKitSettingsNobodyCanStartACall() throws Exception {
        rooms.withoutSettings();

        startAs(customer, UUID.randomUUID()).andExpect(status().isServiceUnavailable())
            .andExpect(jsonPath("$.code").value("CALLS_UNAVAILABLE"));
    }

    @Test
    void whileItRingsOnlyTheCallerGetsAKey() throws Exception {
        var callId = startedBy(customer);

        act(rider, callId, "join-key").andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CALL_NOT_JOINABLE"));
        act(customer, callId, "accept").andExpect(jsonPath("$.joinKey").doesNotExist());
        assertThat(rooms.isOpen(callId)).isFalse();

        act(customer, callId, "join-key").andExpect(status().isOk())
            .andExpect(jsonPath("$.token").value("key-for-CUSTOMER-" + callId));
        assertThat(rooms.isOpen(callId)).isTrue();
        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("RINGING"));
    }

    @Test
    void theRoomOfACallNobodyAnsweredIsClosed() throws Exception {
        var callId = startedBy(customer);
        act(customer, callId, "join-key").andExpect(status().isOk());

        act(customer, callId, "hang-up").andExpect(jsonPath("$.endReason").value("CANCELLED"));
        roomJob.runOnce();

        assertThat(rooms.isOpen(callId)).isFalse();
    }

    @Test
    void anEndedCallGivesNoKey() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");
        act(customer, callId, "hang-up");

        for (var side : new String[] {customer, rider}) {
            act(side, callId, "join-key").andExpect(status().isConflict());
        }
        act(rider, callId, "accept").andExpect(jsonPath("$.status").value("ENDED")).andExpect(jsonPath("$.joinKey").doesNotExist());
    }

    @Test
    void aStrangerGetsNoKey() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");

        act(bearer(UUID.randomUUID(), ActorType.CUSTOMER), callId, "join-key").andExpect(status().isNotFound());
    }

    @Test
    void aCallThatEndsWhileTheRoomOpensGivesNoKeyAndClosesTheRoom() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");
        rooms.whileOpening(() -> {
            rooms.whileOpening(() -> { });
            hangUpNow(callId);
            roomJob.runOnce();
        });

        act(customer, callId, "join-key").andExpect(status().isConflict());

        assertThat(rooms.isOpen(callId)).isTrue();
        roomJob.runOnce();
        assertThat(rooms.isOpen(callId)).isFalse();
    }

    @Test
    void whenLiveKitFailsAtAcceptTheCallFails() throws Exception {
        var callId = startedBy(customer);
        rooms.goDown();

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"))
            .andExpect(jsonPath("$.endReason").value("FAILED")).andExpect(jsonPath("$.joinKey").doesNotExist());

        assertThat(history(customer)).singleElement()
            .satisfies(entry -> assertThat(entry.get("callOutcome").asText()).isEqualTo("FAILED"));
        view(customer, "active").andExpect(status().isNoContent());
        view(rider, "active").andExpect(status().isNoContent());
    }

    @Test
    void aRoomCreatedAfterLiveKitSeemedToFailIsStillClosed() throws Exception {
        var callId = startedBy(customer);
        rooms.answerTooLate();
        act(rider, callId, "accept").andExpect(jsonPath("$.endReason").value("FAILED"));

        roomJob.runOnce();
        rooms.finishOpening(callId);
        jdbc.update("update calls.voice_call set room_close_due_at = room_close_due_at - interval '11 seconds' where id = ?", callId);
        roomJob.runOnce();

        assertThat(rooms.isOpen(callId)).isFalse();
    }

    @Test
    void aRepeatedAcceptNeverEndsARunningCallWhenLiveKitIsDown() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");
        bothJoin(callId);
        rooms.goDown();

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CONNECTED"));
        act(rider, callId, "join-key").andExpect(status().isBadGateway());
    }

    @Test
    void keysAreLimitedToTenAMinute() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");
        for (var attempt = 0; attempt < 10; attempt++) {
            act(customer, callId, "join-key").andExpect(status().isOk());
        }

        act(customer, callId, "join-key").andExpect(status().isTooManyRequests());
    }

    @Test
    void theRoomIsOpenedWithoutHoldingTheCallRow() throws Exception {
        var callId = startedBy(customer);
        var locked = new AtomicReference<Object>();
        rooms.whileOpening(() -> locked.set(CompletableFuture.supplyAsync(() -> transaction.execute(tx ->
            jdbc.queryForObject("select id from calls.voice_call where id = ? for update nowait", UUID.class, callId)))
            .orTimeout(5, TimeUnit.SECONDS).join()));

        act(rider, callId, "accept").andExpect(jsonPath("$.status").value("CONNECTING"));

        assertThat(locked.get()).isEqualTo(callId);
    }

    private void hangUpNow(UUID callId) {
        try {
            act(rider, callId, "hang-up");
        } catch (Exception failure) {
            throw new IllegalStateException(failure);
        }
    }
}
