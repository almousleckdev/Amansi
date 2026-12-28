package com.amansi.calls.application;

import com.amansi.calls.CallTestBase;
import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.driveridentity.application.DriverAccountDeleted;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallEndingIntegrationTests extends CallTestBase {

    @Autowired CallTimeoutJob job;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;

    @BeforeEach
    void collectTheOrder() {
        pickUp();
    }

    @Test
    void anUnansweredCallIsMissedAfterFortyFiveSeconds() throws Exception {
        var callId = startedBy(customer);
        letPass(callId, Duration.ofSeconds(40));
        job.runOnce();
        assertThat(statusOf(callId)).isEqualTo("RINGING");

        letPass(callId, Duration.ofSeconds(6));
        job.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("MISSED"));
        startAs(rider, UUID.randomUUID()).andExpect(status().isCreated());
    }

    @Test
    void aConnectedCallIsCutAtThreeMinutes() throws Exception {
        var callId = connectedCall();
        letPass(callId, Duration.ofSeconds(181));

        job.runOnce();

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("TIME_LIMIT"))
            .andExpect(jsonPath("$.durationMs").value(180_000));
        assertThat(history(rider).get(0).get("callDurationMs").asLong()).isEqualTo(180_000);
    }

    @Test
    void twoInstancesEndACallOnce() throws Exception {
        var callId = startedBy(customer);
        letPass(callId, Duration.ofSeconds(46));

        CompletableFuture.allOf(CompletableFuture.runAsync(job::runOnce), CompletableFuture.runAsync(job::runOnce)).join();

        assertThat(statusOf(callId)).isEqualTo("ENDED");
        assertThat(history(customer)).hasSize(1);
    }

    @Test
    void deliveringTheOrderEndsTheCall() throws Exception {
        var callId = connectedCall();

        deliverWithTheRightCode();

        await(() -> statusOf(callId).equals("ENDED"));
        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("ORDER_ENDED"));
        assertThat(history(customer).get(0).get("callOutcome").asText()).isEqualTo("ANSWERED");
    }

    @Test
    void answeringAfterTheDeliveryEndsTheCall() throws Exception {
        var callId = startedBy(customer);
        seed.setOrderStatus(orderId, "DELIVERED");

        act(rider, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"))
            .andExpect(jsonPath("$.endReason").value("ORDER_ENDED"));

        view(customer, "active").andExpect(status().isNoContent());
        view(rider, "active").andExpect(status().isNoContent());
        assertThat(history(customer)).hasSize(1);
    }

    @Test
    void deliveringTheOrderWhileThePhonesConnectEndsTheCallOnce() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");

        deliverWithTheRightCode();
        await(() -> statusOf(callId).equals("ENDED"));
        bothJoin(callId);

        view(customer, callId.toString()).andExpect(jsonPath("$.endReason").value("ORDER_ENDED"));
        assertThat(history(customer)).singleElement()
            .satisfies(entry -> assertThat(entry.get("callOutcome").asText()).isEqualTo("FAILED"));
        view(customer, "active").andExpect(status().isNoContent());
        view(rider, "active").andExpect(status().isNoContent());
    }

    @Test
    void aWrongDeliveryCodeDoesNotEndTheCall() throws Exception {
        reachTheCustomer();
        var callId = connectedCall();
        var wrong = "0000".equals(tasks.findById(taskId).orElseThrow().deliveryCode()) ? "1111" : "0000";

        deliveries.complete(riderId, taskId, wrong);

        assertThat(statusOf(callId)).isEqualTo("CONNECTED");
    }

    @Test
    void deletingACustomerRemovesTheirCalls() throws Exception {
        startedBy(customer);

        transaction.executeWithoutResult(tx -> events.publishEvent(new CustomerAccountDeleted(customerId, null)));

        await(() -> storedCalls() == 0);
    }

    @Test
    void deletingARiderRemovesTheirCalls() throws Exception {
        startedBy(customer);

        transaction.executeWithoutResult(tx -> events.publishEvent(new DriverAccountDeleted(riderId)));

        await(() -> storedCalls() == 0);
    }

    private long storedCalls() {
        return jdbc.queryForObject(
            "select count(*) from calls.voice_call where conversation_id = ?", Long.class, conversation);
    }
}
