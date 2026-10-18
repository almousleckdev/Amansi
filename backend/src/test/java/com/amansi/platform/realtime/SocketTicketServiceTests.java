package com.amansi.platform.realtime;

import com.amansi.platform.api.InvalidCredentialsException;
import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class SocketTicketServiceTests {

    private final UUID account = UUID.randomUUID();
    private final UUID party = UUID.randomUUID();
    private final InMemorySocketTicketStore store = new InMemorySocketTicketStore();
    private final MutableSocketSessionVerifier sessions = new MutableSocketSessionVerifier();
    private final SocketTicketService tickets = new SocketTicketService(store, sessions);

    @Test
    void aTicketCarriesTheScopeThePartyAndTheCurrentSession() {
        sessions.open(account, "session-1");

        var ticket = tickets.issue("tracking", "VENDOR_STAFF", account, "VENDOR", party);

        assertThat(tickets.redeem(ticket.value())).hasValueSatisfying(identity -> {
            assertThat(identity.scope()).isEqualTo("tracking");
            assertThat(identity.actorType()).isEqualTo("VENDOR_STAFF");
            assertThat(identity.accountId()).isEqualTo(account);
            assertThat(identity.partyType()).isEqualTo("VENDOR");
            assertThat(identity.partyId()).isEqualTo(party);
            assertThat(identity.sessionId()).isEqualTo("session-1");
        });
    }

    @Test
    void aTicketCanBeRedeemedOnlyOnce() {
        sessions.open(account, "session-1");
        var ticket = tickets.issue("chat", "CUSTOMER", account, "CUSTOMER", party);

        assertThat(tickets.redeem(ticket.value())).isPresent();
        assertThat(tickets.redeem(ticket.value())).isEmpty();
    }

    @Test
    void noTicketIsIssuedWithoutAnActiveSession() {
        assertThatThrownBy(() -> tickets.issue("chat", "CUSTOMER", account, "CUSTOMER", party))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void aTicketIssuedBeforeANewLoginIsNotRedeemable() {
        sessions.open(account, "session-1");
        var ticket = tickets.issue("chat", "CUSTOMER", account, "CUSTOMER", party);
        sessions.open(account, "session-2");

        assertThat(tickets.redeem(ticket.value())).isEmpty();
    }

    @Test
    void anIdentityIsCurrentOnlyWhileItsSessionIs() {
        sessions.open(account, "session-1");
        var identity = new SocketIdentity("chat", "CUSTOMER", account, "CUSTOMER", party, "session-1");

        assertThat(tickets.isCurrent(identity)).isTrue();
        sessions.open(account, "session-2");
        assertThat(tickets.isCurrent(identity)).isFalse();
    }
}
