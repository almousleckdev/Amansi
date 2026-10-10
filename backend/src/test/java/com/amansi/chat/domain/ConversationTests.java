package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ConversationTests {

    private static final Instant NOW = Instant.parse("2026-10-08T12:00:00Z");

    private final UUID orderId = UUID.randomUUID();
    private final UUID businessId = UUID.randomUUID();
    private final Party customer = Party.customer(UUID.randomUUID());
    private final Party vendor = Party.vendor(businessId);
    private final Party rider = Party.rider(UUID.randomUUID());

    private Conversation order(ConversationKind kind, Party one, Party other) {
        return Conversation.forOrder(kind, orderId, "AMS-1", businessId, one, other, NOW);
    }

    @Test
    void theTwoPartiesAreKeptInAFixedOrderWhoeverOpensIt() {
        var byCustomer = order(ConversationKind.CUSTOMER_VENDOR, customer, vendor);
        var byVendor = order(ConversationKind.CUSTOMER_VENDOR, vendor, customer);

        assertThat(byCustomer.first()).isEqualTo(customer);
        assertThat(byCustomer.second()).isEqualTo(vendor);
        assertThat(byVendor.first()).isEqualTo(customer);
        assertThat(byVendor.second()).isEqualTo(vendor);
    }

    @Test
    void onlyItsTwoPartiesAreInvolvedAndEachSeesTheOther() {
        var conversation = order(ConversationKind.CUSTOMER_RIDER, customer, rider);

        assertThat(conversation.involves(customer)).isTrue();
        assertThat(conversation.involves(rider)).isTrue();
        assertThat(conversation.involves(vendor)).isFalse();
        assertThat(conversation.counterpartOf(customer)).isEqualTo(rider);
        assertThat(conversation.counterpartOf(rider)).isEqualTo(customer);
        assertThatThrownBy(() -> conversation.counterpartOf(vendor)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aPairThatIsNotAllowedForTheKindIsRefused() {
        assertThatThrownBy(() -> order(ConversationKind.CUSTOMER_VENDOR, customer, rider))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> order(ConversationKind.SUPPORT, customer, vendor))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theRiderOfAConversationIsFoundOnlyWhenThereIsOne() {
        assertThat(order(ConversationKind.VENDOR_RIDER, vendor, rider).rider()).contains(rider);
        assertThat(order(ConversationKind.CUSTOMER_VENDOR, customer, vendor).rider()).isEmpty();
    }

    @Test
    void aSupportConversationIsNeverTiedToAnOrderAndStaysWithSupport() {
        var support = Conversation.support(customer, NOW);

        assertThat(support.kind()).isEqualTo(ConversationKind.SUPPORT);
        assertThat(support.orderId()).isNull();
        assertThat(support.second()).isEqualTo(Party.support());
        assertThat(support.counterpartOf(customer)).isEqualTo(Party.support());
        assertThat(support.counterpartOf(Party.support())).isEqualTo(customer);
        assertThatThrownBy(() -> Conversation.support(Party.support(), NOW)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void suspendingEndsItOnceAndRemembersWhen() {
        var conversation = order(ConversationKind.CUSTOMER_VENDOR, customer, vendor);

        assertThat(conversation.isActive()).isTrue();
        assertThat(conversation.suspend(NOW)).isTrue();
        assertThat(conversation.suspend(NOW.plusSeconds(60))).isFalse();
        assertThat(conversation.isActive()).isFalse();
        assertThat(conversation.suspendedAt()).isEqualTo(NOW);
    }
}
