package com.amansi.calls;

import com.amansi.calls.application.CallPresenceService;
import com.amansi.calls.domain.CallRole;
import com.amansi.testsupport.DeliveryWorldTestBase;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.JsonNode;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Import(FakeVoiceRoomsConfiguration.class)
@TestPropertySource(properties = "amansi.calls.enabled=true")
public abstract class CallTestBase extends DeliveryWorldTestBase {

    @Autowired protected JdbcTemplate jdbc;
    @Autowired protected FakeVoiceRooms rooms;
    @Autowired protected RecordingIphoneCallPush iphones;
    @Autowired protected CallPresenceService presence;

    protected UUID conversation;

    @BeforeEach
    protected void openTheRiderChat() throws Exception {
        rooms.reset();
        assignRider();
        conversation = riderConversation();
        registerAndroid(customer, customerId);
        registerAndroid(rider, riderId);
    }

    protected static String phoneOf(UUID accountId) {
        return "phone-of-" + accountId;
    }

    private void registerAndroid(String authorization, UUID accountId) throws Exception {
        mockMvc.perform(put(base(authorization) + "/devices/call-token").header("Authorization", authorization)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"platform\":\"ANDROID\",\"token\":\"%s\"}".formatted(phoneOf(accountId))))
            .andExpect(status().isNoContent());
    }

    protected UUID riderConversation() throws Exception {
        for (var item : read(mockMvc.perform(get("/api/v1/customer/chat/conversations").header("Authorization", customer)))) {
            if (item.get("kind").asText().equals("CUSTOMER_RIDER")) {
                return UUID.fromString(item.get("id").asText());
            }
        }
        throw new AssertionError("the customer has no conversation with the rider");
    }

    protected String base(String authorization) {
        return authorization.equals(rider) ? "/api/v1/driver" : "/api/v1/customer";
    }

    protected ResultActions startAs(String authorization, UUID clientCallId) throws Exception {
        return mockMvc.perform(jsonPost(base(authorization) + "/calls", authorization,
            "{\"conversationId\":\"%s\",\"clientCallId\":\"%s\"}".formatted(conversation, clientCallId)));
    }

    protected UUID startedBy(String authorization) throws Exception {
        return UUID.fromString(read(startAs(authorization, UUID.randomUUID())).get("id").asText());
    }

    protected ResultActions act(String authorization, UUID callId, String action) throws Exception {
        return mockMvc.perform(post(base(authorization) + "/calls/" + callId + "/" + action)
            .header("Authorization", authorization));
    }

    protected ResultActions view(String authorization, String path) throws Exception {
        return mockMvc.perform(get(base(authorization) + "/calls/" + path).header("Authorization", authorization));
    }

    protected void bothJoin(UUID callId) {
        rooms.arrive(callId, CallRole.CUSTOMER, Instant.now());
        rooms.arrive(callId, CallRole.RIDER, Instant.now());
        presence.refresh(callId);
    }

    protected UUID connectedCall() throws Exception {
        var callId = startedBy(customer);
        act(rider, callId, "accept");
        bothJoin(callId);
        return callId;
    }

    protected String statusOf(UUID callId) {
        return jdbc.queryForObject("select status from calls.voice_call where id = ?", String.class, callId);
    }

    protected JsonNode history(String authorization) throws Exception {
        return read(mockMvc.perform(get(base(authorization) + "/chat/conversations/" + conversation + "/messages")
            .header("Authorization", authorization))).get("items");
    }

    protected long unread(String authorization) throws Exception {
        return read(mockMvc.perform(get(base(authorization) + "/chat/conversations/" + conversation)
            .header("Authorization", authorization))).get("unreadCount").asLong();
    }

    protected void letPass(UUID callId, Duration time) {
        var seconds = time.toSeconds();
        jdbc.update("""
            update calls.voice_call
            set created_at = created_at - make_interval(secs => ?), answered_at = answered_at - make_interval(secs => ?),
                connected_at = connected_at - make_interval(secs => ?), deadline_at = deadline_at - make_interval(secs => ?),
                absent_since = absent_since - make_interval(secs => ?)
            where id = ?
            """, seconds, seconds, seconds, seconds, seconds, callId);
    }
}
