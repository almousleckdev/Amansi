package com.amansi.chat.interfaces;

import com.amansi.chat.domain.ConversationRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatRestaurantThreadIntegrationTests extends ChatTestBase {

    @Autowired ConversationRepository conversationRepository;

    private UUID thread() throws Exception {
        return UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
    }

    private long restaurantChats(String authorization) throws Exception {
        long count = 0;
        for (var item : conversations(authorization)) {
            if (item.get("kind").asText().equals("CUSTOMER_VENDOR")) {
                count++;
            }
        }
        return count;
    }

    @Test
    void theCustomerAndTheRestaurantShareOneThreadWhateverTheNumberOfOrders() throws Exception {
        var first = thread();
        anotherOrderFromTheSameRestaurant();

        assertThat(thread()).isEqualTo(first);
        assertThat(restaurantChats(customer)).isEqualTo(1);
        assertThat(restaurantChats(vendor)).isEqualTo(1);
        assertThat(UUID.fromString(conversationWith(vendor, "CUSTOMER").get("id").asText())).isEqualTo(first);
    }

    @Test
    void theThreadIsClosedWhileThereIsNoRunningOrderAndOpensAgainWithTheNextOne() throws Exception {
        var thread = thread();
        send(customer, thread, "First order question");
        seed.setOrderStatus(orderId, "DELIVERED");

        postAs(customer, "/conversations/" + thread + "/messages", text(UUID.randomUUID(), "Too late"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
        assertThat(conversationWith(customer, "VENDOR").get("canSend").asBoolean()).isFalse();
        assertThat(conversationWith(customer, "VENDOR").get("status").asText()).isEqualTo("ENDED");
        assertThat(read(getAs(customer, "/conversations/" + thread + "/messages")).get("items")).hasSize(1);

        anotherOrderFromTheSameRestaurant();

        assertThat(conversationWith(customer, "VENDOR").get("canSend").asBoolean()).isTrue();
        send(customer, thread, "Second order question");
        assertThat(read(getAs(customer, "/conversations/" + thread + "/messages")).get("items")).hasSize(2);
    }

    @Test
    void everyMessageRemembersTheOrderItWasSentFor() throws Exception {
        var thread = thread();
        send(customer, thread, "About the first");
        seed.setOrderStatus(orderId, "DELIVERED");
        var second = anotherOrderFromTheSameRestaurant();
        send(vendor, thread, "About the second");

        var items = read(getAs(customer, "/conversations/" + thread + "/messages")).get("items");

        assertThat(items.get(0).get("orderReference").asText()).isEqualTo(event.reference());
        assertThat(items.get(1).get("orderReference").asText()).isNotEqualTo(event.reference());
        assertThat(second).isNotEqualTo(orderId);
    }

    @Test
    void theCustomerCanOpenTheRestaurantChatFromTheRestaurantPage() throws Exception {
        var opened = read(postAs(customer, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId))
            .andExpect(status().isOk()));

        assertThat(UUID.fromString(opened.get("id").asText())).isEqualTo(thread());
        assertThat(opened.get("canSend").asBoolean()).isTrue();
    }

    @Test
    void aCustomerWhoNeverOrderedCannotStartAChatWithTheRestaurant() throws Exception {
        var newcomer = strangerCustomer();

        postAs(newcomer, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_NO_ORDER"));
    }

    @Test
    void aPastCustomerOpensTheirOldThreadToReadItButCannotWrite() throws Exception {
        var thread = thread();
        send(customer, thread, "Hello");
        seed.setOrderStatus(orderId, "DELIVERED");

        var opened = read(postAs(customer, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId))
            .andExpect(status().isOk()));

        assertThat(opened.get("canSend").asBoolean()).isFalse();
    }

    @Test
    void onlyACustomerCanOpenARestaurantChat() throws Exception {
        postAs(vendor, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId)).andExpect(status().isNotFound());
        postAs(rider, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId)).andExpect(status().isNotFound());
    }

    @Test
    void anotherCustomerCannotReadTheThread() throws Exception {
        var thread = thread();
        var stranger = strangerCustomer();

        getAs(stranger, "/conversations/" + thread).andExpect(status().isNotFound());
        getAs(stranger, "/conversations/" + thread + "/messages").andExpect(status().isNotFound());
    }
}
