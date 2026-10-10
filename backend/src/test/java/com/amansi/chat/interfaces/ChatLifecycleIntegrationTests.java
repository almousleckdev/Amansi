package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.ConversationStatus;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatLifecycleIntegrationTests extends ChatTestBase {

    private static final String ENDED = "This order has ended. You can view the chat history.";

    @Autowired ConversationRepository conversationRepository;

    UUID withRestaurant;
    UUID riderWithCustomer;
    UUID riderWithRestaurant;

    @BeforeEach
    void startChatting() throws Exception {
        assignRider();
        pickUp();
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        riderWithCustomer = UUID.fromString(conversationWith(rider, "CUSTOMER").get("id").asText());
        riderWithRestaurant = UUID.fromString(conversationWith(rider, "VENDOR").get("id").asText());
        send(customer, withRestaurant, "Please ring the bell");
        send(rider, riderWithCustomer, "Almost there");
        send(vendor, riderWithRestaurant, "The bag is ready");
    }

    @Test
    void whileTheDeliveryIsRunningEveryoneCanTalkInRealTime() throws Exception {
        send(vendor, withRestaurant, "Noted");
        send(rider, riderWithCustomer, "Two minutes");
        send(rider, riderWithRestaurant, "Picked up");

        assertThat(conversationWith(customer, "VENDOR").get("canSend").asBoolean()).isTrue();
        assertThat(conversationWith(customer, "RIDER").get("canSend").asBoolean()).isTrue();
        assertThat(conversationWith(vendor, "RIDER").get("canSend").asBoolean()).isTrue();
    }

    @Test
    void aWrongCodeDoesNotEndTheChats() throws Exception {
        reachTheCustomer();
        var wrong = "0000".equals(tasks.findById(taskId).orElseThrow().deliveryCode()) ? "1111" : "0000";

        deliveries.complete(riderId, taskId, wrong);

        send(customer, withRestaurant, "I am coming down");
        assertThat(conversationWith(customer, "VENDOR").get("canSend").asBoolean()).isTrue();
    }

    @Test
    void theChatsEndWhenTheRiderEntersTheRightCodeAndTheBackendConfirmsTheDelivery() throws Exception {
        deliverWithTheRightCode();

        for (var actor : new String[] {customer, vendor, rider}) {
            for (var item : conversations(actor)) {
                if (!item.get("kind").asText().equals("SUPPORT")) {
                    assertThat(item.get("status").asText()).isEqualTo("ENDED");
                    assertThat(item.get("canSend").asBoolean()).isFalse();
                    assertThat(item.get("blockedCode").asText()).isEqualTo("CHAT_ENDED");
                    assertThat(item.get("blockedMessage").asText()).isEqualTo(ENDED);
                }
            }
        }
    }

    @Test
    void afterTheDeliverySendingIsRefusedByTheServerEvenIfTheAppStillShowsTheBox() throws Exception {
        deliverWithTheRightCode();

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Thanks!"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED")).andExpect(jsonPath("$.detail").value(ENDED));
        postAs(vendor, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Enjoy"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
        postAs(rider, "/conversations/" + riderWithCustomer + "/messages", text(UUID.randomUUID(), "Delivered"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
        postAs(rider, "/conversations/" + riderWithRestaurant + "/messages", text(UUID.randomUUID(), "Done"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
    }

    @Test
    void afterTheDeliveryTheWholeHistoryCanStillBeRead() throws Exception {
        send(vendor, withRestaurant, "Noted");
        deliverWithTheRightCode();

        var history = read(getAs(customer, "/conversations/" + withRestaurant + "/messages").andExpect(status().isOk()));

        assertThat(history.get("items")).extracting(item -> item.get("body").asText())
            .containsExactly("Please ring the bell", "Noted");
        assertThat(read(getAs(rider, "/conversations/" + riderWithCustomer + "/messages")).get("items")).hasSize(1);
        assertThat(read(getAs(vendor, "/conversations/" + riderWithRestaurant + "/messages")).get("items")).hasSize(1);
        getAs(customer, "/conversations/" + withRestaurant).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ENDED"));
    }

    @Test
    void anEndedChatCanStillBeMarkedAsRead() throws Exception {
        send(vendor, withRestaurant, "Noted");
        deliverWithTheRightCode();

        postAs(customer, "/conversations/" + withRestaurant + "/read", "{\"upToSequence\":2}").andExpect(status().isNoContent());

        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isZero();
    }

    @Test
    void aRetryOfAMessageSentJustBeforeTheEndReturnsTheStoredMessageInsteadOfAnError() throws Exception {
        var clientId = UUID.randomUUID();
        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(clientId, "Last one")).andExpect(status().isCreated());
        deliverWithTheRightCode();

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(clientId, "Last one")).andExpect(status().isOk());
    }

    @Test
    void theEndIsRememberedInTheDatabaseNotJustComputed() throws Exception {
        deliverWithTheRightCode();

        await(() -> conversationRepository.findById(riderWithCustomer).orElseThrow().status() == ConversationStatus.SUSPENDED);
        assertThat(conversationRepository.findById(riderWithCustomer).orElseThrow().suspendedAt()).isNotNull();
        assertThat(conversationRepository.findById(withRestaurant).orElseThrow().status()).isEqualTo(ConversationStatus.ACTIVE);
    }

    @Test
    void aCancelledOrRejectedOrderAlsoEndsTheChat() throws Exception {
        seed.setOrderStatus(orderId, "CANCELLED");

        postAs(customer, "/conversations/" + withRestaurant + "/messages", text(UUID.randomUUID(), "Why?"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
        assertThat(conversationWith(customer, "VENDOR").get("status").asText()).isEqualTo("ENDED");
    }

    @Test
    void supportStaysOpenWhateverHappensToTheOrder() throws Exception {
        deliverWithTheRightCode();
        var support = supportConversationOf(customer);

        postAs(customer, "/conversations/" + support + "/messages", text(UUID.randomUUID(), "I have a question about my refund"))
            .andExpect(status().isCreated());
        assertThat(conversations(customer).get(0).get("canSend").asBoolean()).isTrue();
    }
}
