package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Party;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.SentPush;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatPushFallbackIntegrationTests extends ChatTestBase {

    @Autowired ChatPresence presence;

    UUID withRestaurant;

    @BeforeEach
    void registerThePhonesAndOpenTheChat() throws Exception {
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        conversationWith(vendor, "CUSTOMER");
        register("/api/v1/customer/devices/push-token", customer, "customer-phone", "ANDROID");
        register("/api/v1/driver/devices/push-token", rider, "rider-phone", "IOS");
    }

    private void register(String path, String authorization, String token, String platform) throws Exception {
        mockMvc.perform(put(path).header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"%s\",\"platform\":\"%s\",\"locale\":\"en\"}".formatted(token, platform)))
            .andExpect(status().isNoContent());
    }

    private List<SentPush> pushesTo(String token) {
        return pushes.sent().stream().filter(sent -> sent.token().equals(token)).toList();
    }

    @Test
    void anOfflineCustomerGetsAPushWhenTheRestaurantWrites() throws Exception {
        send(vendor, withRestaurant, "Your order is on the stove");

        await(() -> !pushesTo("customer-phone").isEmpty());
        var push = pushesTo("customer-phone").get(0);
        assertThat(push.message().title()).isEqualTo("New message");
        assertThat(push.message().data()).containsEntry("type", "CHAT_MESSAGE")
            .containsEntry("conversationId", withRestaurant.toString());
        assertThat(push.message().title() + push.message().body()).doesNotContain("stove");
    }

    @Test
    void aCustomerWhoIsConnectedIsNotPushedBecauseTheyAlreadyGetTheMessageLive() throws Exception {
        presence.connected(Party.customer(customerId), "socket-1");

        send(vendor, withRestaurant, "Your order is on the stove");
        Thread.sleep(800);

        assertThat(pushesTo("customer-phone")).isEmpty();
    }

    @Test
    void onceTheyDisconnectThePushesStartAgain() throws Exception {
        presence.connected(Party.customer(customerId), "socket-1");
        presence.disconnected(Party.customer(customerId), "socket-1");

        send(vendor, withRestaurant, "Back again");

        await(() -> !pushesTo("customer-phone").isEmpty());
    }

    @Test
    void aBurstOfMessagesMakesOnePushNotAFlood() throws Exception {
        send(vendor, withRestaurant, "one");
        send(vendor, withRestaurant, "two");
        send(vendor, withRestaurant, "three");

        await(() -> !pushesTo("customer-phone").isEmpty());
        Thread.sleep(500);
        assertThat(pushesTo("customer-phone")).hasSize(1);
    }

    @Test
    void theSenderIsNeverPushedTheirOwnMessage() throws Exception {
        send(customer, withRestaurant, "Hello restaurant");
        Thread.sleep(500);

        assertThat(pushesTo("customer-phone")).isEmpty();
    }

    @Test
    void everyLoggedInStaffBrowserOfTheRestaurantIsPushedWhenTheCustomerWrites() throws Exception {
        var secondStaff = bearer(seed.staffAccount(businessId, "MANAGER"), com.amansi.identityinfrastructure.domain.ActorType.VENDOR_STAFF);
        register("/api/v1/vendor/devices/push-token", vendor, "owner-browser", "WEB");
        register("/api/v1/vendor/devices/push-token", secondStaff, "manager-browser", "WEB");

        send(customer, withRestaurant, "Is it ready?");

        await(() -> !pushesTo("owner-browser").isEmpty() && !pushesTo("manager-browser").isEmpty());
        var push = pushesTo("owner-browser").get(0);
        assertThat(push.platform().name()).isEqualTo("WEB");
        assertThat(push.message().data()).containsEntry("path", "/chat?conversation=" + withRestaurant);
    }

    @Test
    void anOpenRestaurantPanelDoesNotSilenceTheRestaurantsPhone() throws Exception {
        var manager = bearer(seed.staffAccount(businessId, "MANAGER"), com.amansi.identityinfrastructure.domain.ActorType.VENDOR_STAFF);
        register("/api/v1/vendor/devices/push-token", vendor, "owner-browser", "WEB");
        register("/api/v1/vendor/devices/push-token", manager, "manager-phone", "ANDROID");
        presence.connected(Party.vendor(businessId), "panel-socket");

        send(customer, withRestaurant, "Is it ready?");

        await(() -> !pushesTo("manager-phone").isEmpty());
        Thread.sleep(500);
        assertThat(pushesTo("manager-phone")).hasSize(1);
        assertThat(pushesTo("owner-browser")).isEmpty();
    }

    @Test
    void theRiderIsPushedWhenTheRestaurantWritesAfterAcceptance() throws Exception {
        assignRider();
        var riderChat = UUID.fromString(conversationWith(vendor, "RIDER").get("id").asText());

        send(vendor, riderChat, "Bag is on the counter");

        await(() -> pushesTo("rider-phone").stream().anyMatch(sent -> "CHAT_MESSAGE".equals(sent.message().data().get("type"))));
        var chatPush = pushesTo("rider-phone").stream()
            .filter(sent -> "CHAT_MESSAGE".equals(sent.message().data().get("type"))).findFirst().orElseThrow();
        assertThat(chatPush.message().data()).containsEntry("conversationId", riderChat.toString());
    }

    @Test
    void supportRepliesPushThePersonButTheirOwnMessagesToSupportPushNobody() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "I need help");
        Thread.sleep(500);
        assertThat(pushes.sent()).isEmpty();

        var agent = adminBearer(Set.of(Permission.SUPPORT_READ, Permission.SUPPORT_MANAGE));
        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", agent)
            .contentType(MediaType.APPLICATION_JSON).content(text(UUID.randomUUID(), "We are on it")))
            .andExpect(status().isCreated());

        await(() -> !pushesTo("customer-phone").isEmpty());
    }

    @Test
    void aMessageThatWasRefusedPushesNobody() throws Exception {
        assignRider();
        deliverWithTheRightCode();
        Thread.sleep(500);
        pushes.reset();

        postAs(vendor, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "too late")).andExpect(status().isConflict());
        Thread.sleep(500);

        assertThat(pushesTo("customer-phone")).noneMatch(sent -> "CHAT_MESSAGE".equals(sent.message().data().get("type")));
    }
}
