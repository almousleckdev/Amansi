package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallDataEraser;
import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallLimits;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.RoomPresence;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class JdbcCallRepositoryIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant T = Instant.parse("2026-12-28T12:00:00.123456Z");
    private static final CallLimits LIMITS =
        new CallLimits(Duration.ofSeconds(45), Duration.ofSeconds(20), Duration.ofSeconds(180), Duration.ofSeconds(20));

    @Autowired CallRepository calls;
    @Autowired CallDataEraser eraser;
    @Autowired TransactionTemplate transaction;

    final CallParty customer = new CallParty(CallRole.CUSTOMER, UUID.randomUUID());
    final CallParty rider = new CallParty(CallRole.RIDER, UUID.randomUUID());
    final String order = "AMS-" + UUID.randomUUID();

    @Test
    void aCallIsReadBackAsItWasWritten() {
        var ringing = placed(customer, rider);
        assertThat(calls.findById(ringing.id())).contains(ringing);
        assertThat(calls.findByClientCallId(customer, ringing.clientCallId())).contains(ringing);
        assertThat(calls.findByClientCallId(rider, ringing.clientCallId())).isEmpty();
        assertThat(calls.findLiveOf(customer)).contains(ringing);
        assertThat(calls.findLiveOf(rider)).contains(ringing);
        assertThat(calls.liveIdsOfOrder(order)).containsExactly(ringing.id());

        var connected = connected(ringing);
        save(connected);
        assertThat(calls.findById(ringing.id())).contains(connected);

        var absent = connected.seen(RoomPresence.nobody(), T.plusSeconds(20), LIMITS);
        save(absent);
        assertThat(calls.findById(ringing.id())).contains(absent);

        var ended = connected.end(CallEndReason.HUNG_UP, T.plusSeconds(60));
        save(ended);
        assertThat(calls.findById(ringing.id())).contains(ended);
        assertThat(calls.findLiveOf(customer)).isEmpty();
        assertThat(calls.liveIdsOfOrder(order)).isEmpty();
    }

    @Test
    void theSameRequestIsStoredOnce() {
        var call = call(customer, rider);
        var repeated = VoiceCall.ring(
            call.conversationId(), order, customer, rider, call.clientCallId(), T.plusSeconds(1), LIMITS);

        assertThat(calls.insertIfAbsent(call)).isTrue();
        assertThat(calls.insertIfAbsent(repeated)).isFalse();
        assertThat(calls.findById(repeated.id())).isEmpty();
    }

    @Test
    void nobodyIsInTwoCallsEvenWhenBothPressAtTheSameMoment() throws Exception {
        try (var threads = Executors.newFixedThreadPool(2)) {
            for (var round = 0; round < 20; round++) {
                var one = new CallParty(CallRole.CUSTOMER, UUID.randomUUID());
                var other = new CallParty(CallRole.RIDER, UUID.randomUUID());
                var together = new CyclicBarrier(2);
                Callable<Boolean> outgoing = () -> placeTogether(together, call(one, other));
                Callable<Boolean> incoming = () -> placeTogether(together, call(other, one));

                var results = threads.invokeAll(List.of(outgoing, incoming), 20, TimeUnit.SECONDS);

                assertThat(List.of(results.get(0).get(), results.get(1).get())).containsExactlyInAnyOrder(true, false);
                assertThat(calls.findLiveOf(one)).isPresent().isEqualTo(calls.findLiveOf(other));
            }
        }
    }

    @Test
    void anEndedCallFreesBothPeople() {
        var first = placed(customer, rider);
        assertThat(place(call(rider, customer))).isFalse();

        save(first.end(CallEndReason.CANCELLED, T.plusSeconds(3)));

        assertThat(place(call(rider, customer))).isTrue();
    }

    @Test
    void onlyCallsPastTheirDeadlineAreDue() {
        var call = placed(customer, rider);

        assertThat(calls.dueIds(T.plusSeconds(44), 1000)).doesNotContain(call.id());
        assertThat(calls.dueIds(T.plusSeconds(46), 1000)).contains(call.id());
        assertThat(transaction.<Boolean>execute(tx ->
            calls.findDueForUpdate(call.id(), T.plusSeconds(44)).isPresent())).isFalse();
    }

    @Test
    void aDueCallTakenByOneInstanceIsSkippedByAnother() {
        var call = placed(customer, rider);
        var late = T.plusSeconds(46);

        transaction.executeWithoutResult(tx -> {
            assertThat(calls.findDueForUpdate(call.id(), late)).isPresent();
            var other = CompletableFuture.supplyAsync(() ->
                transaction.<Boolean>execute(second -> calls.findDueForUpdate(call.id(), late).isPresent()));
            assertThat(other).succeedsWithin(Duration.ofSeconds(5)).isEqualTo(false);
        });
    }

    @Test
    void erasingAPersonRemovesTheirCalls() {
        var call = placed(customer, rider);

        eraser.eraseFor(customer);

        assertThat(calls.findById(call.id())).isEmpty();
        assertThat(calls.findLiveOf(rider)).isEmpty();
        assertThat(place(call(rider, new CallParty(CallRole.CUSTOMER, UUID.randomUUID())))).isTrue();
    }

    @Test
    void connectingCallsAreCheckedWithLiveKitInsteadOfExpiringBlindly() {
        var ringing = placed(customer, rider);
        save(ringing.accept(rider, T.plusSeconds(4), LIMITS));
        var late = T.plusSeconds(25);

        assertThat(calls.dueIds(late, 1000)).doesNotContain(ringing.id());
        assertThat(calls.idsToCheck(T.plusSeconds(23), T, 1000)).doesNotContain(ringing.id());
        assertThat(calls.idsToCheck(late, T, 1000)).contains(ringing.id());

        var absent = connected(ringing).seen(RoomPresence.nobody(), T.plusSeconds(20), LIMITS);
        save(absent);
        assertThat(calls.idsToCheck(late, T.plusSeconds(19), 1000)).doesNotContain(ringing.id());
        assertThat(calls.idsToCheck(late, T.plusSeconds(20), 1000)).contains(ringing.id());
    }

    @Test
    void aRoomOpenedAgainWhileItWasBeingClosedStaysOnTheList() {
        var call = placed(customer, rider);
        calls.scheduleRoomClose(call.id(), T);
        var first = calls.roomsToClose(T, 1000).stream().filter(room -> room.callId().equals(call.id())).findFirst().orElseThrow();

        calls.scheduleRoomClose(call.id(), T.plusSeconds(1));
        calls.roomClosed(first);

        var again = calls.roomsToClose(T.plusSeconds(1), 1000).stream().filter(room -> room.callId().equals(call.id())).toList();
        assertThat(again).hasSize(1);
        calls.roomClosed(again.get(0));
        assertThat(calls.roomsToClose(T.plusSeconds(9), 1000)).noneMatch(room -> room.callId().equals(call.id()));
    }

    private VoiceCall connected(VoiceCall ringing) {
        return ringing.accept(rider, T.plusSeconds(4), LIMITS)
            .seen(new RoomPresence(T.plusSeconds(5), T.plusSeconds(6)), T.plusSeconds(6), LIMITS);
    }

    private VoiceCall call(CallParty caller, CallParty callee) {
        return VoiceCall.ring(UUID.randomUUID(), order, caller, callee, UUID.randomUUID(), T, LIMITS);
    }

    private VoiceCall placed(CallParty caller, CallParty callee) {
        var call = call(caller, callee);
        assertThat(place(call)).isTrue();
        return call;
    }

    private boolean place(VoiceCall call) {
        return Boolean.TRUE.equals(transaction.<Boolean>execute(tx -> {
            var placed = calls.insertIfAbsent(call) && calls.occupy(call);
            if (!placed) {
                tx.setRollbackOnly();
            }
            return placed;
        }));
    }

    private boolean placeTogether(CyclicBarrier together, VoiceCall call) throws Exception {
        together.await(10, TimeUnit.SECONDS);
        return place(call);
    }

    private void save(VoiceCall call) {
        transaction.executeWithoutResult(tx -> calls.update(call));
    }
}
