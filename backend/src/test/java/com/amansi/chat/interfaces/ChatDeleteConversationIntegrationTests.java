package com.amansi.chat.interfaces;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatDeleteConversationIntegrationTests extends ChatTestBase {

    UUID withRestaurant;

    @BeforeEach
    void startChatting() throws Exception {
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        send(customer, withRestaurant, "Is it ready?");
        send(vendor, withRestaurant, "Five minutes");
    }

    private void deleteAs(String authorization, UUID conversationId) throws Exception {
        mockMvc.perform(delete(base(authorization) + "/conversations/" + conversationId).header("Authorization", authorization))
            .andExpect(status().isNoContent());
    }

    private boolean listedFor(String authorization, UUID conversationId) throws Exception {
        for (var item : conversations(authorization)) {
            if (item.get("id").asText().equals(conversationId.toString())) {
                return true;
            }
        }
        return false;
    }

    @Test
    void deletingRemovesTheConversationFromMyListOnly() throws Exception {
        deleteAs(customer, withRestaurant);

        assertThat(listedFor(customer, withRestaurant)).isFalse();
        assertThat(listedFor(vendor, withRestaurant)).isTrue();
        assertThat(read(getAs(vendor, "/conversations/" + withRestaurant + "/messages")).get("items")).hasSize(2);
    }

    @Test
    void theMessagesAreKeptForTheOtherSideAndForTheRecord() throws Exception {
        deleteAs(customer, withRestaurant);

        assertThat(conversationWith(vendor, "CUSTOMER").get("lastSequence").asLong()).isEqualTo(2);
        assertThat(conversationRepository().findById(withRestaurant)).isPresent();
    }

    @Test
    void aDeletedConversationComesBackWithOnlyTheNewMessages() throws Exception {
        deleteAs(customer, withRestaurant);

        send(vendor, withRestaurant, "Your order is ready");

        assertThat(listedFor(customer, withRestaurant)).isTrue();
        var items = read(getAs(customer, "/conversations/" + withRestaurant + "/messages")).get("items");
        assertThat(items).hasSize(1);
        assertThat(items.get(0).get("body").asText()).isEqualTo("Your order is ready");
        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isEqualTo(1);
    }

    @Test
    void deletedMessagesAreNotCountedAsUnread() throws Exception {
        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isEqualTo(1);

        deleteAs(customer, withRestaurant);
        send(vendor, withRestaurant, "One more");

        assertThat(read(getAs(customer, "/unread-count")).get("unread").asLong()).isEqualTo(1);
    }

    @Test
    void deletingTwiceIsHarmless() throws Exception {
        deleteAs(customer, withRestaurant);
        deleteAs(customer, withRestaurant);

        assertThat(listedFor(customer, withRestaurant)).isFalse();
    }

    @Test
    void theRestaurantAndTheRiderCanDeleteTheirOwnCopyToo() throws Exception {
        deleteAs(vendor, withRestaurant);

        assertThat(listedFor(vendor, withRestaurant)).isFalse();
        assertThat(listedFor(customer, withRestaurant)).isTrue();

        assignRider();
        var riderChat = UUID.fromString(conversationWith(rider, "VENDOR").get("id").asText());
        deleteAs(rider, riderChat);
        assertThat(listedFor(rider, riderChat)).isFalse();
        assertThat(listedFor(vendor, riderChat)).isTrue();
    }

    @Test
    void theSupportChatCannotBeDeleted() throws Exception {
        var support = supportConversationOf(customer);

        mockMvc.perform(delete(base(customer) + "/conversations/" + support).header("Authorization", customer))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_SUPPORT_NOT_DELETABLE"));
        assertThat(listedFor(customer, support)).isTrue();
    }

    @Test
    void nobodyCanDeleteSomeoneElsesConversation() throws Exception {
        var stranger = strangerCustomer();

        mockMvc.perform(delete(base(stranger) + "/conversations/" + withRestaurant).header("Authorization", stranger))
            .andExpect(status().isNotFound());
        mockMvc.perform(delete(base(rider) + "/conversations/" + withRestaurant).header("Authorization", rider))
            .andExpect(status().isNotFound());
        assertThat(listedFor(customer, withRestaurant)).isTrue();
    }

    @Test
    void deletingNeedsALoggedInUser() throws Exception {
        mockMvc.perform(delete("/api/v1/customer/chat/conversations/" + withRestaurant)).andExpect(status().isUnauthorized());
    }

    @Test
    void anUnknownConversationIsNotFound() throws Exception {
        mockMvc.perform(delete(base(customer) + "/conversations/" + UUID.randomUUID()).header("Authorization", customer))
            .andExpect(status().isNotFound());
    }

    private com.amansi.chat.domain.ConversationRepository conversationRepository() {
        return conversationRepository;
    }

    @org.springframework.beans.factory.annotation.Autowired
    com.amansi.chat.domain.ConversationRepository conversationRepository;
}
