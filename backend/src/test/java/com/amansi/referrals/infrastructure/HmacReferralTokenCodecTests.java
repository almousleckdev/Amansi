package com.amansi.referrals.infrastructure;

import org.junit.jupiter.api.Test;

import java.util.Base64;
import java.util.HashSet;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class HmacReferralTokenCodecTests {

    private final HmacReferralTokenCodec codec = new HmacReferralTokenCodec("a-long-enough-secret-for-the-tests-0123456789");

    @Test
    void aTokenOpensBackToTheInvitationItWasMadeFor() {
        var invitation = UUID.randomUUID();

        assertThat(codec.invitationIdOf(codec.tokenFor(invitation))).contains(invitation);
    }

    @Test
    void aTokenIsLongUrlSafeAndHidesNothingButTheInvitation() {
        var token = codec.tokenFor(UUID.randomUUID());

        assertThat(token).matches("[A-Za-z0-9_-]{54}");
        assertThat(token).doesNotContain("=", "+", "/", " ");
    }

    @Test
    void theSameInvitationAlwaysGivesTheSameTokenSoTheQrCodeCanBeShownAgain() {
        var invitation = UUID.randomUUID();

        assertThat(codec.tokenFor(invitation)).isEqualTo(codec.tokenFor(invitation));
    }

    @Test
    void differentInvitationsGiveDifferentTokens() {
        var tokens = new HashSet<String>();
        for (int i = 0; i < 200; i++) {
            tokens.add(codec.tokenFor(UUID.randomUUID()));
        }

        assertThat(tokens).hasSize(200);
    }

    @Test
    void aTokenChangedByEvenOneCharacterIsRefused() {
        var token = codec.tokenFor(UUID.randomUUID());
        for (int index = 0; index < token.length(); index++) {
            var characters = token.toCharArray();
            characters[index] = characters[index] == 'A' ? 'B' : 'A';

            assertThat(codec.invitationIdOf(new String(characters))).as("changed at %d", index).isEmpty();
        }
    }

    @Test
    void anInvitationIdWithAForgedProofIsRefused() {
        var forged = Base64.getUrlEncoder().withoutPadding().encodeToString(new byte[40]);

        assertThat(codec.invitationIdOf(forged)).isEmpty();
    }

    @Test
    void aBareInvitationIdWithoutAProofIsRefused() {
        var id = UUID.randomUUID();
        var bare = java.nio.ByteBuffer.allocate(16).putLong(id.getMostSignificantBits()).putLong(id.getLeastSignificantBits()).array();

        assertThat(codec.invitationIdOf(Base64.getUrlEncoder().withoutPadding().encodeToString(bare))).isEmpty();
        assertThat(codec.invitationIdOf(id.toString())).isEmpty();
    }

    @Test
    void garbageIsRefusedWithoutAnError() {
        assertThat(codec.invitationIdOf("")).isEmpty();
        assertThat(codec.invitationIdOf("   ")).isEmpty();
        assertThat(codec.invitationIdOf("not a token!")).isEmpty();
        assertThat(codec.invitationIdOf("a".repeat(500))).isEmpty();
    }

    @Test
    void aTokenFromAnotherSecretIsRefused() {
        var other = new HmacReferralTokenCodec("a-completely-different-secret-for-another-server");
        var invitation = UUID.randomUUID();

        assertThat(other.invitationIdOf(codec.tokenFor(invitation))).isEmpty();
    }

    @Test
    void surroundingWhitespaceFromPastingIsIgnored() {
        var invitation = UUID.randomUUID();

        assertThat(codec.invitationIdOf("  " + codec.tokenFor(invitation) + "\n")).contains(invitation);
    }
}
