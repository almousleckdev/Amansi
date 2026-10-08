package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ConversationKindTests {

    @Test
    void theAllowedPairsAreCustomerVendorVendorRiderAndCustomerRiderInEitherOrder() {
        assertThat(ConversationKind.between(PartyRole.CUSTOMER, PartyRole.VENDOR)).contains(ConversationKind.CUSTOMER_VENDOR);
        assertThat(ConversationKind.between(PartyRole.VENDOR, PartyRole.CUSTOMER)).contains(ConversationKind.CUSTOMER_VENDOR);
        assertThat(ConversationKind.between(PartyRole.VENDOR, PartyRole.RIDER)).contains(ConversationKind.VENDOR_RIDER);
        assertThat(ConversationKind.between(PartyRole.RIDER, PartyRole.VENDOR)).contains(ConversationKind.VENDOR_RIDER);
        assertThat(ConversationKind.between(PartyRole.CUSTOMER, PartyRole.RIDER)).contains(ConversationKind.CUSTOMER_RIDER);
        assertThat(ConversationKind.between(PartyRole.RIDER, PartyRole.CUSTOMER)).contains(ConversationKind.CUSTOMER_RIDER);
    }

    @Test
    void nobodyChatsWithTheirOwnRoleAndSupportIsNeverAnOrderPair() {
        assertThat(ConversationKind.between(PartyRole.CUSTOMER, PartyRole.CUSTOMER)).isEmpty();
        assertThat(ConversationKind.between(PartyRole.RIDER, PartyRole.RIDER)).isEmpty();
        assertThat(ConversationKind.between(PartyRole.CUSTOMER, PartyRole.SUPPORT)).isEmpty();
        assertThat(ConversationKind.between(PartyRole.SUPPORT, PartyRole.RIDER)).isEmpty();
    }

    @Test
    void onlyTheRiderPairsInvolveARider() {
        assertThat(ConversationKind.CUSTOMER_VENDOR.involvesRider()).isFalse();
        assertThat(ConversationKind.VENDOR_RIDER.involvesRider()).isTrue();
        assertThat(ConversationKind.CUSTOMER_RIDER.involvesRider()).isTrue();
        assertThat(ConversationKind.SUPPORT.isOrderScoped()).isFalse();
    }
}
