package com.amansi.chat.application;

import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Party;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.testsupport.DeliveryWorldTestBase;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.InstanceOfAssertFactories.type;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

class ConversationCallAccessIntegrationTests extends DeliveryWorldTestBase {

    @Autowired ConversationCallAccess access;
    @Autowired ConversationRepository conversations;

    UUID withRider;

    @BeforeEach
    void openTheChats() throws Exception {
        assignRider();
        mockMvc.perform(get("/api/v1/customer/chat/conversations").header("Authorization", customer));
        withRider = conversations.findOfOrder(
            orderId, ConversationKind.CUSTOMER_RIDER, Party.customer(customerId), Party.rider(riderId)).orElseThrow().id();
    }

    @Test
    void aCallIsAllowedOnlyAfterPickup() {
        assertRefused("CHAT_BEFORE_PICKUP");

        pickUp();

        var forCustomer = access.requireCallable(withRider, ConversationSide.CUSTOMER, customerId);
        assertThat(forCustomer).isEqualTo(access.requireCallable(withRider, ConversationSide.RIDER, riderId));
        assertThat(forCustomer.conversationId()).isEqualTo(withRider);
        assertThat(forCustomer.customerId()).isEqualTo(customerId);
        assertThat(forCustomer.riderId()).isEqualTo(riderId);
        assertThat(forCustomer.orderReference()).isNotBlank();
        assertThat(access.stillCallable(withRider)).isTrue();
    }

    @Test
    void aCallIsRefusedOnceTheOrderIsDelivered() {
        deliverWithTheRightCode();

        assertRefused("CHAT_ENDED");
        assertThat(access.stillCallable(withRider)).isFalse();
    }

    @Test
    void aStrangerAndTheRestaurantConversationAnswerNotFound() {
        pickUp();
        var withRestaurant = conversations.findOfParty(Party.customer(customerId), 10).stream()
            .filter(conversation -> conversation.kind() == ConversationKind.CUSTOMER_VENDOR).findFirst().orElseThrow().id();

        assertNotFound(withRider, ConversationSide.CUSTOMER, UUID.randomUUID());
        assertNotFound(withRider, ConversationSide.RIDER, customerId);
        assertNotFound(withRestaurant, ConversationSide.CUSTOMER, customerId);
        assertNotFound(UUID.randomUUID(), ConversationSide.CUSTOMER, customerId);
        assertThat(access.stillCallable(UUID.randomUUID())).isFalse();
        assertThat(access.stillCallable(withRestaurant)).isFalse();
    }

    @Test
    void eachSideSeesTheNameOfTheOther() {
        var riderName = access.counterpartOf(withRider, ConversationSide.CUSTOMER).displayName();
        var customerName = access.counterpartOf(withRider, ConversationSide.RIDER).displayName();

        assertThat(riderName).isNotBlank().isNotEqualTo(customerName);
        assertThat(customerName).isNotBlank();
    }

    private void assertRefused(String code) {
        assertThatThrownBy(() -> access.requireCallable(withRider, ConversationSide.CUSTOMER, customerId))
            .asInstanceOf(type(ConflictException.class)).extracting(ConflictException::code).isEqualTo(code);
    }

    private void assertNotFound(UUID conversation, ConversationSide side, UUID participant) {
        assertThatThrownBy(() -> access.requireCallable(conversation, side, participant))
            .isInstanceOf(ResourceNotFoundException.class);
    }
}
