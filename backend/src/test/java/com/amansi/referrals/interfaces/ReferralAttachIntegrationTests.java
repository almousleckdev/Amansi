package com.amansi.referrals.interfaces;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.JsonNode;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ReferralAttachIntegrationTests extends ReferralTestBase {

    UUID inviter;
    JsonNode invitation;
    String token;
    UUID invitationId;

    @BeforeEach
    void inviterWithAnInvitation() throws Exception {
        inviter = inviterWithDeliveredOrder("Awa");
        invitation = createInvitation(inviter);
        token = invitation.get("token").asText();
        invitationId = UUID.fromString(invitation.get("id").asText());
    }

    @Test
    void aNewCustomerWhoScansTheCodeJoinsAsPendingAndSeesWhoInvitedThem() throws Exception {
        var friend = newCustomer("Moussa");

        attach(friend, token).andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING"))
            .andExpect(jsonPath("$.inviterFirstName").value("Awa"))
            .andExpect(jsonPath("$.referralId").isNotEmpty());
        assertThat(referralSeed.referralsOf(invitationId)).isEqualTo(1);
    }

    @Test
    void scanningTellsTheFriendWhatTheyWillGetOnceThePolicyIsSet() throws Exception {
        enablePolicies();
        var friend = newCustomer("Moussa");

        attach(friend, token).andExpect(status().isOk())
            .andExpect(jsonPath("$.inviteeReward.kind").value("FIXED"))
            .andExpect(jsonPath("$.inviteeReward.value").value(500))
            .andExpect(jsonPath("$.inviteeReward.minimumOrderMinorUnits").value(2000))
            .andExpect(jsonPath("$.inviteeReward.validDays").value(14));
    }

    @Test
    void scanningNeverGrantsAnythingByItself() throws Exception {
        enablePolicies();
        var friend = newCustomer("Moussa");

        attach(friend, token).andExpect(status().isOk());

        assertThat(referralSeed.couponsHeldBy(friend)).isZero();
        assertThat(referralSeed.couponsHeldBy(inviter)).isZero();
        getAs(bearer(friend), CUSTOMER + "/rewards").andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void theFriendCanSeeTheirReferralAndNobodyElseHasOne() throws Exception {
        var friend = newCustomer("Moussa");
        getAs(bearer(friend), CUSTOMER + "/me").andExpect(status().isNoContent());

        attach(friend, token).andExpect(status().isOk());

        getAs(bearer(friend), CUSTOMER + "/me").andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING")).andExpect(jsonPath("$.inviterFirstName").value("Awa"));
        getAs(bearer(inviter), CUSTOMER + "/me").andExpect(status().isNoContent());
    }

    @Test
    void theInviterSeesTheFriendByFirstNameOnlyWithTheStatus() throws Exception {
        var friend = newCustomer("Moussa");
        attach(friend, token).andExpect(status().isOk());

        getAs(bearer(inviter), CUSTOMER).andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].friendFirstName").value("Moussa"))
            .andExpect(jsonPath("$.items[0].status").value("PENDING"))
            .andExpect(jsonPath("$.items[0].reward").doesNotExist());
        var overview = body(getAs(bearer(inviter), CUSTOMER + "/invitation"));
        assertThat(overview.get("invitation").get("usedSlots").asInt()).isEqualTo(1);
        assertThat(overview.get("invitation").get("remainingSlots").asInt()).isEqualTo(4);
    }

    @Test
    void theSameFriendCannotUseTheSameInvitationTwiceOrAnotherInvitation() throws Exception {
        var friend = newCustomer("Moussa");
        attach(friend, token).andExpect(status().isOk());
        var otherInviter = inviterWithDeliveredOrder("Fanta");
        var otherToken = createInvitation(otherInviter).get("token").asText();

        attach(friend, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_ALREADY_REFERRED"));
        attach(friend, otherToken).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_ALREADY_REFERRED"));
        assertThat(referralSeed.referralsOf(invitationId)).isEqualTo(1);
    }

    @Test
    void theInviterCannotUseTheirOwnCode() throws Exception {
        attach(inviter, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_OWN_INVITATION"));
        assertThat(referralSeed.referralsOf(invitationId)).isZero();
    }

    @Test
    void aCustomerWhoAlreadyOrderedIsNotNewAndCannotBeReferred() throws Exception {
        var existing = newCustomer("Fanta");
        orderOf(existing, "PLACED");

        attach(existing, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_NOT_NEW_CUSTOMER"));
        assertThat(referralSeed.referralsOf(invitationId)).isZero();
    }

    @Test
    void aCustomerWhoAlreadyHadADeliveredOrderIsNotNewEither() throws Exception {
        var existing = inviterWithDeliveredOrder("Fanta");

        attach(existing, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_NOT_NEW_CUSTOMER"));
    }

    @Test
    void aCodeThatIsNotAnInvitationIsRefusedWithoutDetails() throws Exception {
        var friend = newCustomer("Moussa");

        for (var bad : new String[] {"abc", "x".repeat(54), inviter.toString(), "00000000-0000-0000-0000-000000000000"}) {
            attach(friend, bad).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_INVALID_CODE"));
        }
        assertThat(referralSeed.referralsOf(invitationId)).isZero();
    }

    @Test
    void aTokenChangedByEvenOneCharacterIsRefused() throws Exception {
        var friend = newCustomer("Moussa");
        var characters = token.toCharArray();
        characters[10] = characters[10] == 'A' ? 'B' : 'A';

        attach(friend, new String(characters)).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_INVALID_CODE"));
    }

    @Test
    void anExpiredInvitationIsRefusedAndMarkedExpired() throws Exception {
        referralSeed.ageInvitation(invitationId, 16);
        var friend = newCustomer("Moussa");

        attach(friend, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_EXPIRED"));
        assertThat(referralSeed.invitationStatus(invitationId)).isEqualTo("EXPIRED");
    }

    @Test
    void aRevokedInvitationIsRefused() throws Exception {
        referralSeed.setInvitationStatus(invitationId, "REVOKED");
        var friend = newCustomer("Moussa");

        attach(friend, token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_REVOKED"));
    }

    @Test
    void anInvitationAcceptsFiveDifferentFriendsAndNoSixth() throws Exception {
        for (int i = 0; i < 5; i++) {
            attach(newCustomer("Friend" + i), token).andExpect(status().isOk());
        }

        assertThat(referralSeed.invitationStatus(invitationId)).isEqualTo("EXHAUSTED");
        attach(newCustomer("Late"), token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_FULL"));
        assertThat(referralSeed.referralsOf(invitationId)).isEqualTo(5);
        var overview = body(getAs(bearer(inviter), CUSTOMER + "/invitation"));
        assertThat(overview.get("invitation").isNull()).isTrue();
    }

    @Test
    void aDeletedInviterCannotBringNewFriends() throws Exception {
        var account = accounts.findById(inviter).orElseThrow();
        account.delete("closed", java.time.Instant.now());
        accounts.save(account);

        attach(newCustomer("Moussa"), token).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_INVITER_UNAVAILABLE"));
    }

    @Test
    void tooManyAttemptsInAnHourAreRateLimited() throws Exception {
        var friend = newCustomer("Moussa");

        for (int i = 0; i < 10; i++) {
            attach(friend, "wrong" + i).andExpect(status().isConflict());
        }

        attach(friend, token).andExpect(status().isTooManyRequests());
        assertThat(referralSeed.referralsOf(invitationId)).isZero();
    }

    @Test
    void theHistoryIsPaged() throws Exception {
        for (int i = 0; i < 3; i++) {
            attach(newCustomer("Friend" + i), token).andExpect(status().isOk());
        }

        getAs(bearer(inviter), CUSTOMER + "?page=0&size=2").andExpect(jsonPath("$.items.length()").value(2)).andExpect(jsonPath("$.total").value(3));
        getAs(bearer(inviter), CUSTOMER + "?page=1&size=2").andExpect(jsonPath("$.items.length()").value(1));
    }

    @Test
    void aFriendCannotReadTheInvitersHistory() throws Exception {
        var friend = newCustomer("Moussa");
        attach(friend, token).andExpect(status().isOk());

        getAs(bearer(friend), CUSTOMER).andExpect(jsonPath("$.total").value(0));
    }
}
