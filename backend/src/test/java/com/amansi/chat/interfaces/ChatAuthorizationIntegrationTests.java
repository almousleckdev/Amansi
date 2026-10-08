package com.amansi.chat.interfaces;

import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatAuthorizationIntegrationTests extends ChatTestBase {

    private static final byte[] PNG = {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0};

    UUID conversation;
    String strangerCustomer;
    String otherRestaurantStaff;
    String otherRider;

    @BeforeEach
    void createTheChatAndSomeOutsiders() throws Exception {
        assignRider();
        conversation = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        send(customer, conversation, "Private to the order");
        strangerCustomer = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        otherRestaurantStaff = bearer(seed.staffAccount(seed.business("Chez Moussa", "ACTIVE")), ActorType.VENDOR_STAFF);
        otherRider = bearer(scenario.approvedDriver(), ActorType.DRIVER);
    }

    private String path(String actor, String tail) {
        return "/api/v1/" + actor + "/chat/conversations/" + conversation + tail;
    }

    private void expectEverythingHidden(String actorPrefix, String authorization) throws Exception {
        mockMvc.perform(get(path(actorPrefix, "")).header("Authorization", authorization)).andExpect(status().isNotFound());
        mockMvc.perform(get(path(actorPrefix, "/messages")).header("Authorization", authorization)).andExpect(status().isNotFound());
        mockMvc.perform(jsonPost(path(actorPrefix, "/messages"), authorization, text(UUID.randomUUID(), "let me in")))
            .andExpect(status().isNotFound());
        mockMvc.perform(jsonPost(path(actorPrefix, "/read"), authorization, "{\"upToSequence\":1}")).andExpect(status().isNotFound());
        mockMvc.perform(multipart(path(actorPrefix, "/images"))
            .file(new MockMultipartFile("file", "a.png", "image/png", PNG)).header("Authorization", authorization))
            .andExpect(status().isNotFound());
    }

    @Test
    void anotherCustomerCannotSeeReadWriteOrMarkAnythingInSomeoneElsesChat() throws Exception {
        expectEverythingHidden("customer", strangerCustomer);

        assertThat(read(getAs(customer, "/conversations/" + conversation + "/messages")).get("items")).hasSize(1);
    }

    @Test
    void anotherRestaurantCannotTouchTheChat() throws Exception {
        expectEverythingHidden("vendor", otherRestaurantStaff);
    }

    @Test
    void aRiderWhoIsNotOnThisDeliveryCannotTouchTheChat() throws Exception {
        expectEverythingHidden("driver", otherRider);
    }

    @Test
    void theRiderOfTheOrderCannotReadTheChatBetweenTheCustomerAndTheRestaurant() throws Exception {
        expectEverythingHidden("driver", rider);
    }

    @Test
    void theCustomerCannotReadTheChatBetweenTheRestaurantAndTheRider() throws Exception {
        var restaurantRiderChat = UUID.fromString(conversationWith(vendor, "RIDER").get("id").asText());

        mockMvc.perform(get("/api/v1/customer/chat/conversations/" + restaurantRiderChat + "/messages").header("Authorization", customer))
            .andExpect(status().isNotFound());
        mockMvc.perform(jsonPost("/api/v1/customer/chat/conversations/" + restaurantRiderChat + "/messages", customer, text(UUID.randomUUID(), "psst")))
            .andExpect(status().isNotFound());
    }

    @Test
    void aSupportConversationBelongsToOnePersonOnly() throws Exception {
        var support = supportConversationOf(customer);

        mockMvc.perform(get("/api/v1/customer/chat/conversations/" + support).header("Authorization", strangerCustomer))
            .andExpect(status().isNotFound());
        mockMvc.perform(jsonPost("/api/v1/vendor/chat/conversations/" + support + "/messages", vendor, text(UUID.randomUUID(), "hi")))
            .andExpect(status().isNotFound());
    }

    @Test
    void anActorCannotUseAnotherActorsChatRoutes() throws Exception {
        mockMvc.perform(get("/api/v1/vendor/chat/conversations").header("Authorization", customer)).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/driver/chat/conversations").header("Authorization", vendor)).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/chat/conversations").header("Authorization", rider)).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/admin/chat/threads").header("Authorization", customer)).andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/v1/customer/chat/ws-ticket").header("Authorization", adminBearer(java.util.Set.of())))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void everyChatRouteNeedsALogin() throws Exception {
        for (var actor : new String[] {"customer", "driver", "vendor"}) {
            mockMvc.perform(get("/api/v1/" + actor + "/chat/conversations")).andExpect(status().isUnauthorized());
            mockMvc.perform(post("/api/v1/" + actor + "/chat/ws-ticket")).andExpect(status().isUnauthorized());
            mockMvc.perform(get("/api/v1/" + actor + "/chat/unread-count")).andExpect(status().isUnauthorized());
        }
        mockMvc.perform(get("/api/v1/admin/chat/threads")).andExpect(status().isUnauthorized());
    }

    @Test
    void whoIsSpeakingComesFromTheLoginNeverFromTheRequest() throws Exception {
        var forged = "{\"clientMessageId\":\"%s\",\"kind\":\"TEXT\",\"body\":\"hi\",\"senderRole\":\"VENDOR\",\"senderId\":\"%s\",\"conversationId\":\"%s\"}"
            .formatted(UUID.randomUUID(), businessId, UUID.randomUUID());

        var sent = read(postAs(customer, "/conversations/" + conversation + "/messages", forged).andExpect(status().isCreated()));

        assertThat(sent.get("senderRole").asText()).isEqualTo("CUSTOMER");
        assertThat(sent.get("conversationId").asText()).isEqualTo(conversation.toString());
    }

    @Test
    void aRiderWhoGaveUpTheDeliveryCanStillReadButNoLongerWrite() throws Exception {
        var riderChat = UUID.fromString(conversationWith(rider, "VENDOR").get("id").asText());
        send(rider, riderChat, "I am on my way");

        deliveries.release(riderId, taskId, "flat tyre");

        postAs(rider, "/conversations/" + riderChat + "/messages", text(UUID.randomUUID(), "still there?"))
            .andExpect(status().isConflict());
        assertThat(read(getAs(rider, "/conversations/" + riderChat + "/messages")).get("items")).hasSize(1);
        assertThat(conversationWith(vendor, "RIDER").get("canSend").asBoolean()).isFalse();
        assertThat(conversationWith(vendor, "RIDER").get("blockedCode").asText()).isEqualTo("CHAT_RIDER_NOT_ASSIGNED");
        send(customer, conversation, "The restaurant chat is unaffected");
    }
}
