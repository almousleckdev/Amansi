package com.amansi.chat.interfaces;

import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatConversationsIntegrationTests extends ChatTestBase {

    private String open(UUID order, String with) {
        return "{\"orderId\":\"%s\",\"with\":\"%s\"}".formatted(order, with);
    }

    @Test
    void theCustomerAlwaysSeesAmansiSupportFirstThenTheRestaurantOfTheirOrder() throws Exception {
        var list = conversations(customer);

        assertThat(list).hasSize(2);
        assertThat(list.get(0).get("kind").asText()).isEqualTo("SUPPORT");
        assertThat(list.get(0).get("counterpart").get("displayName").asText()).isEqualTo("Naddina Support");
        assertThat(list.get(0).get("counterpart").get("role").asText()).isEqualTo("SUPPORT");
        assertThat(list.get(0).get("canSend").asBoolean()).isTrue();
        assertThat(list.get(1).get("kind").asText()).isEqualTo("CUSTOMER_VENDOR");
        assertThat(list.get(1).get("counterpart").get("role").asText()).isEqualTo("VENDOR");
        assertThat(list.get(1).get("counterpart").get("displayName").asText()).isEqualTo("Le Jardin");
        assertThat(list.get(1).get("orderReference").isNull()).isTrue();
    }

    @Test
    void theRestaurantSeesSupportAndTheCustomerOfTheOrder() throws Exception {
        var list = conversations(vendor);

        assertThat(list.get(0).get("kind").asText()).isEqualTo("SUPPORT");
        assertThat(list.get(1).get("kind").asText()).isEqualTo("CUSTOMER_VENDOR");
        assertThat(list.get(1).get("counterpart").get("role").asText()).isEqualTo("CUSTOMER");
    }

    @Test
    void aRiderWithoutADeliveryOnlySeesSupport() throws Exception {
        var list = conversations(rider);

        assertThat(list).hasSize(1);
        assertThat(list.get(0).get("kind").asText()).isEqualTo("SUPPORT");
    }

    @Test
    void beforeARiderAcceptsNobodyCanOpenAChatWithThem() throws Exception {
        postAs(customer, "/conversations/orders", open(orderId, "RIDER"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_RIDER_NOT_ASSIGNED"));
        postAs(vendor, "/conversations/orders", open(orderId, "RIDER"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_RIDER_NOT_ASSIGNED"));
        assertThat(conversations(customer)).extracting(item -> item.get("kind").asText()).doesNotContain("CUSTOMER_RIDER");
        assertThat(conversations(vendor)).extracting(item -> item.get("kind").asText()).doesNotContain("VENDOR_RIDER");
    }

    @Test
    void theRiderCannotOpenAChatForADeliveryTheyDoNotHave() throws Exception {
        postAs(rider, "/conversations/orders", open(orderId, "VENDOR")).andExpect(status().isNotFound());
        postAs(rider, "/conversations/orders", open(orderId, "CUSTOMER")).andExpect(status().isNotFound());
    }

    @Test
    void onceTheRiderAcceptedTheCustomerAndTheRestaurantCanChatWithThem() throws Exception {
        assignRider();

        assertThat(conversationWith(customer, "RIDER").get("kind").asText()).isEqualTo("CUSTOMER_RIDER");
        assertThat(conversationWith(vendor, "RIDER").get("kind").asText()).isEqualTo("VENDOR_RIDER");
        assertThat(conversationWith(rider, "CUSTOMER").get("kind").asText()).isEqualTo("CUSTOMER_RIDER");
        assertThat(conversationWith(rider, "VENDOR").get("kind").asText()).isEqualTo("VENDOR_RIDER");
        assertThat(conversationWith(vendor, "RIDER").get("canSend").asBoolean()).isTrue();
    }

    @Test
    void theCustomerCanOnlyChatWithTheRiderOnceTheOrderIsPickedUp() throws Exception {
        assignRider();
        var chat = conversationWith(customer, "RIDER");

        assertThat(chat.get("canSend").asBoolean()).isFalse();
        assertThat(chat.get("blockedCode").asText()).isEqualTo("CHAT_BEFORE_PICKUP");
        postAs(customer, "/conversations/" + chat.get("id").asText() + "/messages", text(UUID.randomUUID(), "Where are you?"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_BEFORE_PICKUP"));
        postAs(rider, "/conversations/" + conversationWith(rider, "CUSTOMER").get("id").asText() + "/messages", text(UUID.randomUUID(), "Hi"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_BEFORE_PICKUP"));
        assertThat(conversationWith(vendor, "RIDER").get("canSend").asBoolean()).isTrue();

        pickUp();

        assertThat(conversationWith(customer, "RIDER").get("canSend").asBoolean()).isTrue();
        send(customer, UUID.fromString(chat.get("id").asText()), "Thank you");
        send(rider, UUID.fromString(conversationWith(rider, "CUSTOMER").get("id").asText()), "I have your order");
    }

    @Test
    void openingTheSameChatTwiceGivesTheSameConversation() throws Exception {
        assignRider();

        var first = read(postAs(customer, "/conversations/orders", open(orderId, "RIDER")).andExpect(status().isOk()));
        var second = read(postAs(customer, "/conversations/orders", open(orderId, "RIDER")).andExpect(status().isOk()));
        var listed = conversationWith(customer, "RIDER");

        assertThat(second.get("id").asText()).isEqualTo(first.get("id").asText());
        assertThat(listed.get("id").asText()).isEqualTo(first.get("id").asText());
    }

    @Test
    void someoneElsesOrderCannotBeOpenedByGuessingItsId() throws Exception {
        var stranger = bearer(UUID.randomUUID(), com.amansi.identityinfrastructure.domain.ActorType.CUSTOMER);

        mockMvc.perform(jsonPost("/api/v1/customer/chat/conversations/orders", stranger, open(orderId, "VENDOR")))
            .andExpect(status().isNotFound());
        mockMvc.perform(jsonPost("/api/v1/customer/chat/conversations/orders", stranger, open(UUID.randomUUID(), "VENDOR")))
            .andExpect(status().isNotFound());
    }

    @Test
    void nobodyCanChatWithTheirOwnRoleOrWithSupportAboutAnOrder() throws Exception {
        postAs(customer, "/conversations/orders", open(orderId, "CUSTOMER")).andExpect(status().isBadRequest());
        postAs(customer, "/conversations/orders", open(orderId, "SUPPORT")).andExpect(status().isBadRequest());
        postAs(customer, "/conversations/orders", "{}").andExpect(status().isBadRequest());
    }

    @Test
    void theCustomerSeesTheirOrderChatOnlyWhileTheOrderIsRunningButKeepsItAfterwards() throws Exception {
        var id = conversationWith(customer, "VENDOR").get("id").asText();
        send(customer, UUID.fromString(id), "Hello");

        assignRider();
        deliverWithTheRightCode();

        var ended = conversationWith(customer, "VENDOR");
        assertThat(ended.get("id").asText()).isEqualTo(id);
        assertThat(ended.get("status").asText()).isEqualTo("ENDED");
        assertThat(ended.get("canSend").asBoolean()).isFalse();
    }
}
