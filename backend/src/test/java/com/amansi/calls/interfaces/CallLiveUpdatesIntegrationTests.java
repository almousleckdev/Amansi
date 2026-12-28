package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import com.amansi.testsupport.StompTestSocket;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import tools.jackson.databind.JsonNode;

import java.time.Duration;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class CallLiveUpdatesIntegrationTests extends CallTestBase {

    private static final Duration LONG = Duration.ofSeconds(5);
    private static final Duration SHORT = Duration.ofMillis(700);

    @LocalServerPort int port;

    private final List<StompTestSocket> open = new ArrayList<>();

    @BeforeEach
    void collectTheOrder() {
        pickUp();
    }

    @AfterEach
    void closeSockets() {
        open.forEach(StompTestSocket::close);
    }

    @Test
    void bothPeopleSeeEveryStepOfTheirCall() throws Exception {
        var buyer = listening(customer, topicOf(customer));
        var driver = listening(rider, topicOf(rider));

        var callId = startedBy(customer);
        for (var socket : List.of(buyer, driver)) {
            assertThat(next(socket, callId)).containsExactly("RINGING", null);
        }
        act(rider, callId, "accept");
        for (var socket : List.of(buyer, driver)) {
            assertThat(next(socket, callId)).containsExactly("CONNECTING", null);
        }
        act(customer, callId, "hang-up");
        for (var socket : List.of(buyer, driver)) {
            assertThat(next(socket, callId)).containsExactly("ENDED", "HUNG_UP");
        }
    }

    @Test
    void anUpdateHoldsNoNameAndNoNumber() throws Exception {
        var driver = listening(rider, topicOf(rider));

        startedBy(customer);

        var update = driver.nextOfType("CALL_CHANGED", LONG).orElseThrow();
        assertThat(update.propertyNames())
            .containsExactlyInAnyOrder("type", "callId", "conversationId", "status", "endReason");
    }

    @Test
    void nobodyCanListenToSomebodyElsesCalls() throws Exception {
        var curious = listening(customer, topicOf(rider));
        var driver = listening(rider, topicOf(rider));

        startedBy(customer);

        assertThat(driver.nextOfType("CALL_CHANGED", LONG)).isPresent();
        assertThat(curious.nextOfType("CALL_CHANGED", SHORT)).isEmpty();
        curious.awaitClosed(LONG);
        assertThat(curious.isConnected()).isFalse();
    }

    @Test
    void aChangeThatDoesNothingIsNotAnnounced() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "reject");
        var buyer = listening(customer, topicOf(customer));

        act(customer, callId, "hang-up");

        assertThat(buyer.nextOfType("CALL_CHANGED", SHORT)).isEmpty();
    }

    private String topicOf(String authorization) throws Exception {
        return read(view(authorization, "availability")).get("topic").asText();
    }

    private StompTestSocket listening(String authorization, String topic) throws Exception {
        JsonNode ticket = read(mockMvc.perform(post(base(authorization) + "/chat/ws-ticket").header("Authorization", authorization)));
        var socket = StompTestSocket.connect(port, ticket.get("ticket").asText(), objectMapper);
        open.add(socket);
        socket.subscribe(topic);
        return socket;
    }

    private static List<String> next(StompTestSocket socket, UUID callId) throws Exception {
        var update = socket.nextOfType("CALL_CHANGED", LONG).orElseThrow();
        assertThat(update.get("callId").asText()).isEqualTo(callId.toString());
        var reason = update.get("endReason");
        return Arrays.asList(update.get("status").asText(), reason == null || reason.isNull() ? null : reason.asText());
    }
}
