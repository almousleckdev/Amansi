package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.SessionId;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

class TokenSocketSessionVerifierTests {

    private final UUID staff = UUID.randomUUID();
    private final TokenSocketSessionVerifier verifier = new TokenSocketSessionVerifier(mock(TokenService.class));

    @AfterEach
    void signOut() {
        AuthenticatedActorContext.clear();
    }

    @Test
    void aLiveConnectionBelongsToTheDeviceThatAskedForIt() {
        for (var slot : SessionSlot.values()) {
            var session = SessionId.openIn(slot);
            AuthenticatedActorContext.set(new AuthenticatedToken(staff, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, session));

            assertThat(verifier.requestingSessionId(staff, "VENDOR_STAFF")).contains(session.value());
        }
    }

    @Test
    void nobodyGetsALiveConnectionForSomeoneElse() {
        AuthenticatedActorContext.set(new AuthenticatedToken(
            staff, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, SessionId.openIn(SessionSlot.PHONE)));

        assertThat(verifier.requestingSessionId(UUID.randomUUID(), "VENDOR_STAFF")).isEmpty();
        assertThat(verifier.requestingSessionId(staff, "CUSTOMER")).isEmpty();
    }
}
