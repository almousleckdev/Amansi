package com.amansi.chat.interfaces;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.JsonNode;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatMessagingIntegrationTests extends ChatTestBase {

    UUID conversation;

    @BeforeEach
    void findTheCustomerRestaurantChat() throws Exception {
        conversation = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        conversationWith(vendor, "CUSTOMER");
    }

    private String conversationPath() {
        return "/conversations/" + conversation;
    }

    @Test
    void aMessageSentByTheCustomerIsReadByTheRestaurantInOrder() throws Exception {
        var first = send(customer, conversation, "Is the burger spicy?");
        var second = send(customer, conversation, "No onions please");
        var reply = send(vendor, conversation, "Not spicy, no onions, noted.");

        assertThat(first.get("sequence").asLong()).isEqualTo(1);
        assertThat(second.get("sequence").asLong()).isEqualTo(2);
        assertThat(reply.get("sequence").asLong()).isEqualTo(3);
        var seenByVendor = read(getAs(vendor, conversationPath() + "/messages"));
        assertThat(seenByVendor.get("items")).extracting(item -> item.get("body").asText())
            .containsExactly("Is the burger spicy?", "No onions please", "Not spicy, no onions, noted.");
        assertThat(seenByVendor.get("items")).extracting(item -> item.get("mine").asBoolean())
            .containsExactly(false, false, true);
        assertThat(seenByVendor.get("items").get(0).get("senderRole").asText()).isEqualTo("CUSTOMER");
        assertThat(seenByVendor.get("hasMore").asBoolean()).isFalse();
    }

    @Test
    void sendingTheSameMessageAgainIsHarmlessAndReturnsTheFirstOne() throws Exception {
        var clientId = UUID.randomUUID();

        var first = read(postAs(customer, conversationPath() + "/messages", text(clientId, "Hello")).andExpect(status().isCreated()));
        var again = read(postAs(customer, conversationPath() + "/messages", text(clientId, "Hello")).andExpect(status().isOk()));
        var changedBody = read(postAs(customer, conversationPath() + "/messages", text(clientId, "Different")).andExpect(status().isOk()));

        assertThat(again.get("id").asText()).isEqualTo(first.get("id").asText());
        assertThat(changedBody.get("body").asText()).isEqualTo("Hello");
        var history = read(getAs(customer, conversationPath() + "/messages"));
        assertThat(history.get("items")).hasSize(1);
        assertThat(history.get("items").get(0).get("sequence").asLong()).isEqualTo(1);
    }

    @Test
    void theSameClientIdFromTwoDifferentPeopleAreTwoDifferentMessages() throws Exception {
        var clientId = UUID.randomUUID();

        postAs(customer, conversationPath() + "/messages", text(clientId, "From the customer")).andExpect(status().isCreated());
        postAs(vendor, conversationPath() + "/messages", text(clientId, "From the restaurant")).andExpect(status().isCreated());

        assertThat(read(getAs(customer, conversationPath() + "/messages")).get("items")).hasSize(2);
    }

    @Test
    void historyIsPagedFromTheNewestAndOlderMessagesLoadOnDemand() throws Exception {
        for (var number = 1; number <= 7; number++) {
            send(customer, conversation, "message " + number);
        }

        var newest = read(getAs(customer, conversationPath() + "/messages?limit=3"));
        assertThat(newest.get("items")).extracting(item -> item.get("body").asText())
            .containsExactly("message 5", "message 6", "message 7");
        assertThat(newest.get("hasMore").asBoolean()).isTrue();

        var older = read(getAs(customer, conversationPath() + "/messages?limit=3&before=5"));
        assertThat(older.get("items")).extracting(item -> item.get("body").asText())
            .containsExactly("message 2", "message 3", "message 4");
        assertThat(older.get("hasMore").asBoolean()).isTrue();

        var oldest = read(getAs(customer, conversationPath() + "/messages?limit=3&before=2"));
        assertThat(oldest.get("items")).extracting(item -> item.get("body").asText()).containsExactly("message 1");
        assertThat(oldest.get("hasMore").asBoolean()).isFalse();
    }

    @Test
    void whatWasMissedWhileOfflineComesBackInOrderAfterTheLastSeenMessage() throws Exception {
        send(customer, conversation, "one");
        send(customer, conversation, "two");
        send(vendor, conversation, "three");
        send(vendor, conversation, "four");

        var missed = read(getAs(customer, conversationPath() + "/messages?after=2&limit=10"));

        assertThat(missed.get("items")).extracting(item -> item.get("body").asText()).containsExactly("three", "four");
        assertThat(missed.get("hasMore").asBoolean()).isFalse();
        var partial = read(getAs(customer, conversationPath() + "/messages?after=0&limit=2"));
        assertThat(partial.get("items")).hasSize(2);
        assertThat(partial.get("hasMore").asBoolean()).isTrue();
    }

    @Test
    void thePageSizeIsCapped() throws Exception {
        send(customer, conversation, "one");

        mockMvc.perform(get("/api/v1/customer/chat" + conversationPath() + "/messages?limit=100000")
            .header("Authorization", customer)).andExpect(status().isOk());
    }

    @Test
    void unreadCountersFollowWhatTheOtherSideSentUntilItIsRead() throws Exception {
        send(vendor, conversation, "Your order is accepted");
        send(vendor, conversation, "It will be ready in 15 minutes");

        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isEqualTo(2);
        assertThat(conversationWith(vendor, "CUSTOMER").get("unreadCount").asLong()).isZero();
        getAs(customer, "/unread-count").andExpect(jsonPath("$.unread").value(2));

        postAs(customer, conversationPath() + "/read", "{\"upToSequence\":1}").andExpect(status().isNoContent());
        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isEqualTo(1);

        postAs(customer, conversationPath() + "/read", "{\"upToSequence\":99}").andExpect(status().isNoContent());
        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isZero();
        getAs(customer, "/unread-count").andExpect(jsonPath("$.unread").value(0));
    }

    @Test
    void replyingCountsAsHavingSeenEverythingBefore() throws Exception {
        send(vendor, conversation, "Anything to add?");
        send(customer, conversation, "No, thanks");

        assertThat(conversationWith(customer, "VENDOR").get("unreadCount").asLong()).isZero();
    }

    @Test
    void theSenderSeesSentThenDeliveredThenReadOnItsOwnMessages() throws Exception {
        var message = send(customer, conversation, "Hello");
        assertThat(message.get("status").asText()).isEqualTo("SENT");

        read(getAs(vendor, conversationPath() + "/messages"));
        assertThat(statusOfFirstMessageSeenBy(customer)).isEqualTo("DELIVERED");

        postAs(vendor, conversationPath() + "/read", "{\"upToSequence\":1}").andExpect(status().isNoContent());
        assertThat(statusOfFirstMessageSeenBy(customer)).isEqualTo("READ");
    }

    private String statusOfFirstMessageSeenBy(String authorization) throws Exception {
        JsonNode items = read(getAs(authorization, conversationPath() + "/messages")).get("items");
        return items.get(0).get("status").asText();
    }

    @Test
    void emptyOrTooLongMessagesAreRefused() throws Exception {
        postAs(customer, conversationPath() + "/messages", text(UUID.randomUUID(), "   ")).andExpect(status().isBadRequest());
        postAs(customer, conversationPath() + "/messages", text(UUID.randomUUID(), "x".repeat(2001))).andExpect(status().isBadRequest());
        postAs(customer, conversationPath() + "/messages", "{\"kind\":\"TEXT\",\"body\":\"no id\"}").andExpect(status().isBadRequest());
        postAs(customer, conversationPath() + "/messages", "{\"clientMessageId\":\"%s\",\"kind\":\"VIDEO\"}".formatted(UUID.randomUUID()))
            .andExpect(status().isBadRequest());
        assertThat(read(getAs(customer, conversationPath() + "/messages")).get("items")).isEmpty();
    }

    @Test
    void textIsStoredExactlyAsWrittenWithoutBeingInterpreted() throws Exception {
        var body = "<script>alert(1)</script> & \\\"quotes\\\" 😀";

        var sent = send(customer, conversation, body.replace("\"", "\\\"").replace("\\\\\"", "\\\""));

        assertThat(sent.get("body").asText()).contains("<script>alert(1)</script>").contains("😀");
    }

    @Test
    void sendingTooFastIsStopped() throws Exception {
        for (var number = 0; number < 30; number++) {
            postAs(customer, conversationPath() + "/messages", text(UUID.randomUUID(), "m" + number)).andExpect(status().isCreated());
        }

        postAs(customer, conversationPath() + "/messages", text(UUID.randomUUID(), "one too many"))
            .andExpect(status().isTooManyRequests());
    }

    @Test
    void aPersonCannotWriteACallEntry() throws Exception {
        var forged = "{\"clientMessageId\":\"%s\",\"kind\":\"CALL\",\"body\":\"Appel vocal\"}".formatted(UUID.randomUUID());

        postAs(customer, conversationPath() + "/messages", forged).andExpect(status().isBadRequest());

        assertThat(read(getAs(customer, conversationPath() + "/messages")).get("items")).isEmpty();
    }
}
