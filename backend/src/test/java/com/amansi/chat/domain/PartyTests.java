package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PartyTests {

    @Test
    void theSupportPartyHasAFixedIdAndAFixedTopic() {
        assertThat(Party.support().id()).isEqualTo(Party.SUPPORT_ID);
        assertThat(Party.support().topic()).isEqualTo("/topic/chat.party.SUPPORT." + Party.SUPPORT_ID);
        assertThat(Party.support().isSupport()).isTrue();
    }

    @Test
    void everyOtherPartyHasItsOwnTopic() {
        var id = UUID.randomUUID();

        assertThat(Party.customer(id).topic()).isEqualTo("/topic/chat.party.CUSTOMER." + id);
        assertThat(Party.vendor(id).topic()).isEqualTo("/topic/chat.party.VENDOR." + id);
        assertThat(Party.rider(id).topic()).isEqualTo("/topic/chat.party.RIDER." + id);
        assertThat(Party.customer(id).topic()).isNotEqualTo(Party.rider(id).topic());
    }

    @Test
    void aRealPartyCanNeverUseTheSupportIdAndSupportCanNeverUseARealId() {
        assertThatThrownBy(() -> new Party(PartyRole.CUSTOMER, Party.SUPPORT_ID)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new Party(PartyRole.SUPPORT, UUID.randomUUID())).isInstanceOf(IllegalArgumentException.class);
    }
}
