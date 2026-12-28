package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallFlowIntegrationTests extends CallTestBase {

    @Autowired DriverProfileRepository profiles;

    @BeforeEach
    void collectTheOrder() {
        pickUp();
    }

    @Test
    void theCustomerCallsAndTheRiderAnswers() throws Exception {
        var started = read(startAs(customer, UUID.randomUUID()).andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("RINGING")).andExpect(jsonPath("$.direction").value("OUTGOING"))
            .andExpect(jsonPath("$.conversationId").value(conversation.toString()))
            .andExpect(jsonPath("$.deadlineAt").isNotEmpty()).andExpect(jsonPath("$.serverTime").isNotEmpty()));
        var callId = UUID.fromString(started.get("id").asText());

        view(rider, "active").andExpect(status().isOk()).andExpect(jsonPath("$.id").value(callId.toString()))
            .andExpect(jsonPath("$.direction").value("INCOMING")).andExpect(jsonPath("$.counterpartName").isNotEmpty());
        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CONNECTING"));
        bothJoin(callId);
        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("CONNECTED"))
            .andExpect(jsonPath("$.connectedAt").isNotEmpty());
        letPass(callId, Duration.ofSeconds(92));
        act(customer, callId, "hang-up").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"))
            .andExpect(jsonPath("$.endReason").value("HUNG_UP"));

        view(customer, "active").andExpect(status().isNoContent());
        view(rider, "active").andExpect(status().isNoContent());
        for (var side : new String[] {customer, rider}) {
            assertThat(history(side)).singleElement().satisfies(entry -> {
                assertThat(entry.get("callOutcome").asText()).isEqualTo("ANSWERED");
                assertThat(entry.get("callDurationMs").asLong()).isBetween(92_000L, 100_000L);
                assertThat(entry.get("senderRole").asText()).isEqualTo("CUSTOMER");
            });
            assertThat(unread(side)).isZero();
        }
    }

    @Test
    void theRiderCallsAndTheCustomerRejects() throws Exception {
        var callId = startedBy(rider);

        act(customer, callId, "reject").andExpect(status().isOk()).andExpect(jsonPath("$.endReason").value("REJECTED"));

        assertThat(history(customer)).singleElement().satisfies(entry -> {
            assertThat(entry.get("callOutcome").asText()).isEqualTo("REJECTED");
            assertThat(entry.get("senderRole").asText()).isEqualTo("RIDER");
        });
    }

    @Test
    void eachSideSeesOnlyTheHiddenNumberOfTheOther() throws Exception {
        profiles.save(DriverProfile.startFor(riderId, Instant.now()));
        var customerPhone = "+22376" + String.format("%06d", Math.floorMod(customerId.hashCode(), 1_000_000));
        jdbc.update(
            "insert into customeridentity.customer_account (id, phone_number, phone_verified) values (?, ?, true)",
            customerId, customerPhone);
        var riderPhone = accounts.findById(riderId).orElseThrow().phoneNumber().value();

        var asCustomer = read(startAs(customer, UUID.randomUUID()).andExpect(status().isCreated()));
        var asRider = read(view(rider, "active").andExpect(status().isOk()));

        assertThat(asCustomer.get("counterpartPhone").asText()).isEqualTo(PhoneNumber.hidden(riderPhone));
        assertThat(asRider.get("counterpartPhone").asText()).isEqualTo(PhoneNumber.hidden(customerPhone));
        assertThat(asCustomer.toString() + asRider).doesNotContain(riderPhone).doesNotContain(customerPhone);
    }

    @Test
    void anAccountWithoutANumberIsShownWithoutOne() throws Exception {
        startedBy(rider);

        view(customer, "active").andExpect(status().isOk());
        view(rider, "active").andExpect(jsonPath("$.counterpartPhone").value(nullValue()));
    }

    @Test
    void theCallerGivesUp() throws Exception {
        var callId = startedBy(customer);

        act(customer, callId, "hang-up").andExpect(jsonPath("$.endReason").value("CANCELLED"));

        assertThat(history(rider).get(0).get("callOutcome").asText()).isEqualTo("MISSED");
        assertThat(unread(rider)).isEqualTo(1);
        assertThat(unread(customer)).isZero();
    }

    @Test
    void repeatingTheStartReturnsTheSameCallEvenAfterItEnded() throws Exception {
        var clientCallId = UUID.randomUUID();
        var first = read(startAs(customer, clientCallId).andExpect(status().isCreated())).get("id").asText();
        startAs(customer, clientCallId).andExpect(status().isOk()).andExpect(jsonPath("$.id").value(first));
        act(customer, UUID.fromString(first), "hang-up");

        startAs(customer, clientCallId).andExpect(status().isOk()).andExpect(jsonPath("$.id").value(first))
            .andExpect(jsonPath("$.status").value("ENDED"));

        assertThat(history(customer)).hasSize(1);
        view(rider, "active").andExpect(status().isNoContent());
    }

    @Test
    void endingACallTwiceRecordsItOnce() throws Exception {
        var callId = startedBy(customer);

        act(rider, callId, "reject").andExpect(jsonPath("$.endReason").value("REJECTED"));
        act(customer, callId, "hang-up").andExpect(status().isOk()).andExpect(jsonPath("$.endReason").value("REJECTED"));
        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"));

        assertThat(history(customer)).hasSize(1);
    }

    @Test
    void aSecondCallIsRefusedWhileOneIsLive() throws Exception {
        startedBy(customer);

        for (var side : new String[] {customer, rider}) {
            startAs(side, UUID.randomUUID()).andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("CALL_BUSY"));
        }
    }

    @Test
    void theSixthCallInTenMinutesIsRefused() throws Exception {
        var clientCallId = UUID.randomUUID();
        for (var round = 0; round < 5; round++) {
            clientCallId = UUID.randomUUID();
            var callId = UUID.fromString(read(startAs(customer, clientCallId).andExpect(status().isCreated())).get("id").asText());
            act(customer, callId, "hang-up");
        }

        startAs(customer, clientCallId).andExpect(status().isOk());
        startAs(customer, UUID.randomUUID()).andExpect(status().isTooManyRequests());
        startAs(rider, UUID.randomUUID()).andExpect(status().isCreated());
    }

    @Test
    void answeringAfterTheDeadlineIsAMissedCall() throws Exception {
        var callId = startedBy(customer);
        letPass(callId, Duration.ofSeconds(46));

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"))
            .andExpect(jsonPath("$.endReason").value("MISSED"));

        assertThat(history(customer).get(0).get("callOutcome").asText()).isEqualTo("MISSED");
        view(customer, "active").andExpect(status().isNoContent());
    }

    @Test
    void attemptsRefusedBecauseOfABusyLineDoNotUseUpTheAllowance() throws Exception {
        var live = startedBy(customer);
        for (var attempt = 0; attempt < 5; attempt++) {
            startAs(rider, UUID.randomUUID()).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CALL_BUSY"));
        }
        act(customer, live, "hang-up");

        startAs(rider, UUID.randomUUID()).andExpect(status().isCreated());
    }

    @Test
    void aCallerCannotHideTheirCallBehindAMessageWithTheSameId() throws Exception {
        var callId = startedBy(customer);
        mockMvc.perform(jsonPost("/api/v1/customer/chat/conversations/" + conversation + "/messages", customer,
            "{\"clientMessageId\":\"%s\",\"kind\":\"TEXT\",\"body\":\"Hello\"}".formatted(callId))).andExpect(status().isCreated());

        act(customer, callId, "hang-up");

        assertThat(history(rider)).extracting(entry -> entry.get("kind").asText()).containsExactly("TEXT", "CALL");
    }
}
