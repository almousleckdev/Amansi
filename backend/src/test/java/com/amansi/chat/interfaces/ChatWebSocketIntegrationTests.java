package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Party;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.realtime.SocketSessionSweeper;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.StompTestSocket;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.MediaType;
import tools.jackson.databind.JsonNode;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ChatWebSocketIntegrationTests extends ChatTestBase {

    private static final Duration LONG = Duration.ofSeconds(5);
    private static final Duration SHORT = Duration.ofMillis(700);

    @LocalServerPort int port;
    @Autowired SocketSessionSweeper guard;
    @Autowired ChatPresence presence;
    @Autowired StringRedisTemplate redis;

    final List<StompTestSocket> open = new ArrayList<>();
    UUID withRestaurant;

    @BeforeEach
    void findTheChat() throws Exception {
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        conversationWith(vendor, "CUSTOMER");
    }

    @AfterEach
    void closeSockets() {
        open.forEach(StompTestSocket::close);
    }

    private String ticketOf(String authorization) throws Exception {
        var url = authorization.equals(customer) || authorization.equals(rider) || authorization.equals(vendor)
            ? base(authorization) + "/ws-ticket" : "/api/v1/admin/chat/ws-ticket";
        var response = mockMvc.perform(post(url).header("Authorization", authorization)).andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        return objectMapper.readTree(response).get("ticket").asText();
    }

    private JsonNode ticketBody(String authorization, String path) throws Exception {
        return objectMapper.readTree(mockMvc.perform(post(path).header("Authorization", authorization)).andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString());
    }

    private StompTestSocket socketOf(String authorization) throws Exception {
        return socketOf(authorization, base(authorization));
    }

    private StompTestSocket socketOf(String authorization, String basePath) throws Exception {
        var ticket = ticketBody(authorization, basePath + "/ws-ticket");
        var socket = StompTestSocket.connect(port, ticket.get("ticket").asText(), objectMapper);
        socket.subscribe(ticket.get("partyTopic").asText());
        open.add(socket);
        return socket;
    }

    @Test
    void theTicketNamesTheEndpointAndTheOnlyTopicThePersonMayListenTo() throws Exception {
        var ticket = ticketBody(customer, "/api/v1/customer/chat/ws-ticket");

        assertThat(ticket.get("endpoint").asText()).isEqualTo("/ws");
        assertThat(ticket.get("partyTopic").asText()).isEqualTo("/topic/chat.party.CUSTOMER." + customerId);
        assertThat(ticket.get("expiresInSeconds").asInt()).isEqualTo(30);
        assertThat(ticketBody(vendor, "/api/v1/vendor/chat/ws-ticket").get("partyTopic").asText())
            .isEqualTo("/topic/chat.party.VENDOR." + businessId);
    }

    @Test
    void aMessageReachesTheOtherSideTheMomentItIsSentWithoutAnyPolling() throws Exception {
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);
        var clientId = UUID.randomUUID();

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(clientId, "Hello live")).andExpect(status().isCreated());

        var received = restaurant.nextOfType("MESSAGE", LONG).orElseThrow();
        assertThat(received.get("conversationId").asText()).isEqualTo(withRestaurant.toString());
        assertThat(received.get("message").get("body").asText()).isEqualTo("Hello live");
        assertThat(received.get("message").get("senderRole").asText()).isEqualTo("CUSTOMER");
        assertThat(received.get("message").get("sequence").asLong()).isEqualTo(1);
        assertThat(received.get("message").get("clientMessageId").asText()).isEqualTo(clientId.toString());
        var echo = buyer.nextOfType("MESSAGE", LONG).orElseThrow();
        assertThat(echo.get("message").get("clientMessageId").asText()).isEqualTo(clientId.toString());
    }

    @Test
    void everyStaffMemberOfTheRestaurantReceivesTheMessageLive() throws Exception {
        var secondStaff = bearer(seed.staffAccount(businessId, "MANAGER"), ActorType.VENDOR_STAFF);
        var owner = socketOf(vendor);
        var manager = socketOf(secondStaff, "/api/v1/vendor/chat");

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Anyone there?")).andExpect(status().isCreated());

        assertThat(owner.nextOfType("MESSAGE", LONG)).isPresent();
        assertThat(manager.nextOfType("MESSAGE", LONG)).isPresent();
    }

    @Test
    void messagesOfOtherPeoplesChatsNeverArrive() throws Exception {
        var otherCustomer = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        var bystander = socketOf(otherCustomer, "/api/v1/customer/chat");

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Not for you")).andExpect(status().isCreated());
        postAs(vendor, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Nor this")).andExpect(status().isCreated());

        assertThat(bystander.next(SHORT)).isEmpty();
    }

    @Test
    void aTicketWorksOnceOnly() throws Exception {
        var ticket = ticketOf(customer);

        var first = StompTestSocket.connect(port, ticket, objectMapper);
        open.add(first);
        var second = StompTestSocket.attempt(port, ticket, objectMapper);
        open.add(second);

        assertThat(first.isConnected()).isTrue();
        assertThat(second.isConnected()).isFalse();
    }

    @Test
    void aMissingOrMadeUpTicketIsRefused() throws Exception {
        var made = StompTestSocket.attempt(port, "not-a-real-ticket", objectMapper);
        var none = StompTestSocket.attempt(port, null, objectMapper);
        open.add(made);
        open.add(none);

        assertThat(made.isConnected()).isFalse();
        assertThat(none.isConnected()).isFalse();
    }

    @Test
    void aLoginTokenCannotBeUsedInPlaceOfATicket() throws Exception {
        var socket = StompTestSocket.attempt(port, customer.substring("Bearer ".length()), objectMapper);
        open.add(socket);

        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void listeningToSomeoneElsesTopicIsRefusedAndEndsTheConnection() throws Exception {
        var socket = StompTestSocket.connect(port, ticketOf(customer), objectMapper);
        open.add(socket);

        socket.subscribe("/topic/chat.party.VENDOR." + businessId);

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void aCustomerCannotListenToTheSupportTopic() throws Exception {
        var socket = StompTestSocket.connect(port, ticketOf(customer), objectMapper);
        open.add(socket);

        socket.subscribe(Party.support().topic());

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void sendingToAnythingButTheChatHandlersIsRefused() throws Exception {
        var socket = socketOf(customer);

        socket.send("/topic/chat.party.VENDOR." + businessId);

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void theOtherSideSeesTypingAsItHappens() throws Exception {
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);

        buyer.send("/app/chat/conversations/" + withRestaurant + "/typing");

        var typing = restaurant.nextOfType("TYPING", LONG).orElseThrow();
        assertThat(typing.get("conversationId").asText()).isEqualTo(withRestaurant.toString());
        assertThat(typing.get("role").asText()).isEqualTo("CUSTOMER");
        assertThat(buyer.receivesNothingOfType("TYPING", SHORT)).isTrue();
    }

    @Test
    void typingIsThrottledSoTheOtherSideIsNotFlooded() throws Exception {
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);

        for (var keystroke = 0; keystroke < 5; keystroke++) {
            buyer.send("/app/chat/conversations/" + withRestaurant + "/typing");
        }

        assertThat(restaurant.nextOfType("TYPING", LONG)).isPresent();
        assertThat(restaurant.receivesNothingOfType("TYPING", SHORT)).isTrue();
    }

    @Test
    void typingInAChatThatIsNotYoursGoesNowhere() throws Exception {
        var restaurant = socketOf(vendor);
        var stranger = socketOf(bearer(UUID.randomUUID(), ActorType.CUSTOMER), "/api/v1/customer/chat");

        stranger.send("/app/chat/conversations/" + withRestaurant + "/typing");

        assertThat(restaurant.receivesNothingOfType("TYPING", SHORT)).isTrue();
    }

    @Test
    void typingStopsBeingRelayedOnceTheChatHasEnded() throws Exception {
        assignRider();
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);
        deliverWithTheRightCode();
        restaurant.nextOfType("CONVERSATION_ENDED", LONG);

        buyer.send("/app/chat/conversations/" + withRestaurant + "/typing");

        assertThat(restaurant.receivesNothingOfType("TYPING", SHORT)).isTrue();
    }

    @Test
    void theOtherSideSeesYouComeOnlineAndGoOffline() throws Exception {
        var restaurant = socketOf(vendor);

        var buyer = socketOf(customer);
        var online = restaurant.nextOfType("PRESENCE", LONG).orElseThrow();
        assertThat(online.get("role").asText()).isEqualTo("CUSTOMER");
        assertThat(online.get("online").asBoolean()).isTrue();
        assertThat(conversationWith(vendor, "CUSTOMER").get("counterpart").get("online").asBoolean()).isTrue();

        buyer.close();
        var offline = restaurant.nextOfType("PRESENCE", LONG).orElseThrow();
        assertThat(offline.get("online").asBoolean()).isFalse();
        await(() -> !presence.isOnline(Party.customer(customerId)));
        assertThat(conversationWith(vendor, "CUSTOMER").get("counterpart").get("online").asBoolean()).isFalse();
    }

    @Test
    void youStayOnlineWhileAnyOfYourDevicesIsConnected() throws Exception {
        var restaurant = socketOf(vendor);
        var phone = socketOf(customer);
        restaurant.nextOfType("PRESENCE", LONG).orElseThrow();
        var tablet = socketOf(customer);

        phone.close();

        assertThat(restaurant.receivesNothingOfType("PRESENCE", SHORT)).isTrue();
        assertThat(presence.isOnline(Party.customer(customerId))).isTrue();
        assertThat(tablet.isConnected()).isTrue();
    }

    @Test
    void theSenderLearnsWhenTheMessageWasDeliveredAndWhenItWasRead() throws Exception {
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);
        restaurant.nextOfType("PRESENCE", LONG);

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Is it ready?")).andExpect(status().isCreated());

        var delivered = buyer.nextOfType("DELIVERED", LONG).orElseThrow();
        assertThat(delivered.get("role").asText()).isEqualTo("VENDOR");
        assertThat(delivered.get("sequence").asLong()).isEqualTo(1);

        postAs(vendor, "/conversations/" + withRestaurant + "/read", "{\"upToSequence\":1}").andExpect(status().isNoContent());

        var read = buyer.nextOfType("READ", LONG).orElseThrow();
        assertThat(read.get("role").asText()).isEqualTo("VENDOR");
        assertThat(read.get("sequence").asLong()).isEqualTo(1);
    }

    @Test
    void aConnectedPersonIsNotPushedButAnOfflineOneIs() throws Exception {
        mockMvc.perform(put("/api/v1/customer/devices/push-token").header("Authorization", customer).contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"customer-phone\",\"platform\":\"ANDROID\",\"locale\":\"en\"}")).andExpect(status().isNoContent());
        var buyer = socketOf(customer);

        send(vendor, withRestaurant, "While you are looking");
        Thread.sleep(800);
        assertThat(pushes.sent()).noneMatch(sent -> "CHAT_MESSAGE".equals(sent.message().data().get("type")));

        buyer.close();
        await(() -> !presence.isOnline(Party.customer(customerId)));
        var throttles = redis.keys("chat:push:*");
        if (throttles != null && !throttles.isEmpty()) {
            redis.delete(throttles);
        }
        send(vendor, withRestaurant, "While you are away");

        await(() -> pushes.sent().stream().anyMatch(sent -> "CHAT_MESSAGE".equals(sent.message().data().get("type"))));
    }

    @Test
    void afterAnInterruptionTheClientCatchesUpFromTheLastMessageItSawAndThenGoesLiveAgain() throws Exception {
        var buyer = socketOf(customer);
        send(vendor, withRestaurant, "before the drop");
        var lastSeen = buyer.nextOfType("MESSAGE", LONG).orElseThrow().get("message").get("sequence").asLong();
        buyer.close();

        send(vendor, withRestaurant, "missed one");
        send(vendor, withRestaurant, "missed two");

        var reconnected = socketOf(customer);
        var missed = read(getAs(customer, "/conversations/" + withRestaurant + "/messages?after=" + lastSeen));
        assertThat(missed.get("items")).extracting(item -> item.get("body").asText()).containsExactly("missed one", "missed two");
        send(vendor, withRestaurant, "live again");
        var live = reconnected.nextOfType("MESSAGE", LONG).orElseThrow();
        assertThat(live.get("message").get("body").asText()).isEqualTo("live again");
        assertThat(live.get("message").get("sequence").asLong()).isEqualTo(lastSeen + 3);
    }

    @Test
    void bothSidesAreToldTheMomentTheDeliveryEndsTheChat() throws Exception {
        assignRider();
        conversations(customer);
        conversations(vendor);
        conversations(rider);
        var restaurant = socketOf(vendor);
        var buyer = socketOf(customer);
        var courier = socketOf(rider);

        deliverWithTheRightCode();

        for (var socket : List.of(restaurant, buyer, courier)) {
            var ended = socket.nextOfType("CONVERSATION_ENDED", LONG).orElseThrow();
            assertThat(ended.get("conversationId")).isNotNull();
        }
    }

    @Test
    void whenSomeoneLogsInElsewhereTheOldConnectionIsClosed() throws Exception {
        var socket = socketOf(customer);
        assertThat(socket.isConnected()).isTrue();

        bearer(customerId, ActorType.CUSTOMER);
        guard.sweep();

        socket.awaitClosed(LONG);
        assertThat(socket.isConnected()).isFalse();
        await(() -> !presence.isOnline(Party.customer(customerId)));
    }

    @Test
    void aTicketFromTheOldLoginStopsWorkingAfterANewLogin() throws Exception {
        var oldTicket = ticketOf(customer);

        bearer(customerId, ActorType.CUSTOMER);

        var socket = StompTestSocket.attempt(port, oldTicket, objectMapper);
        open.add(socket);
        assertThat(socket.isConnected()).isFalse();
    }

    @Test
    void supportStaffSeeCustomersMessagesLiveAndTheCustomerSeesTheReplyLive() throws Exception {
        var support = supportConversationOf(customer);
        var agent = adminBearer(Set.of(Permission.SUPPORT_READ, Permission.SUPPORT_MANAGE));
        var adminTicket = ticketBody(agent, "/api/v1/admin/chat/ws-ticket");
        var staffSocket = StompTestSocket.connect(port, adminTicket.get("ticket").asText(), objectMapper);
        open.add(staffSocket);
        staffSocket.subscribe(adminTicket.get("partyTopic").asText());
        var buyer = socketOf(customer);

        postAs(customer, "/conversations/" + support + "/messages", text(UUID.randomUUID(), "Need help")).andExpect(status().isCreated());
        var asked = staffSocket.nextOfType("MESSAGE", LONG).orElseThrow();
        assertThat(asked.get("message").get("body").asText()).isEqualTo("Need help");

        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", agent)
            .contentType(MediaType.APPLICATION_JSON).content(text(UUID.randomUUID(), "Here to help"))).andExpect(status().isCreated());
        var answered = buyer.nextOfType("MESSAGE", LONG).orElseGet(() -> null);
        while (answered != null && !"SUPPORT".equals(answered.get("message").get("senderRole").asText())) {
            answered = buyer.nextOfType("MESSAGE", LONG).orElse(null);
        }
        assertThat(answered).isNotNull();
        assertThat(answered.get("message").get("body").asText()).isEqualTo("Here to help");
    }

    @Test
    void anAdminWithoutSupportPermissionCannotGetATicket() throws Exception {
        mockMvc.perform(post("/api/v1/admin/chat/ws-ticket").header("Authorization", adminBearer(Set.of())))
            .andExpect(status().isForbidden());
    }
}
