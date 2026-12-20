package com.amansi.referrals.interfaces;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ReferralInvitationIntegrationTests extends ReferralTestBase {

    @Test
    void everyReferralRouteNeedsALoggedInCustomer() throws Exception {
        mockMvc.perform(get(CUSTOMER + "/invitation")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(CUSTOMER + "/invitation")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(CUSTOMER + "/attach")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(CUSTOMER)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(CUSTOMER + "/rewards")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(CUSTOMER + "/me")).andExpect(status().isUnauthorized());
    }

    @Test
    void aCustomerWhoHasNotReceivedAnOrderYetCannotInvite() throws Exception {
        var newcomer = newCustomer("Awa");

        getAs(bearer(newcomer), CUSTOMER + "/invitation")
            .andExpect(status().isOk()).andExpect(jsonPath("$.unlocked").value(false)).andExpect(jsonPath("$.invitation").doesNotExist());
        postAs(bearer(newcomer), CUSTOMER + "/invitation", "")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_NOT_UNLOCKED"));
    }

    @Test
    void anOrderThatIsStillInProgressOrWasCancelledDoesNotUnlockInvitations() throws Exception {
        var customer = newCustomer("Awa");
        referralSeed.markPaidInProgress(orderOf(customer, "PLACED"));
        referralSeed.markCancelled(orderOf(customer, "PLACED"));

        postAs(bearer(customer), CUSTOMER + "/invitation", "").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("REFERRAL_NOT_UNLOCKED"));
    }

    @Test
    void afterTheFirstDeliveredOrderTheCustomerCanCreateAnInvitationValidForFifteenDays() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");

        var invitation = createInvitation(inviter);

        assertThat(invitation.get("token").asText()).matches("[A-Za-z0-9_-]{54}");
        assertThat(invitation.get("link").asText()).isEqualTo("https://naddinaexpress.com/r/" + invitation.get("token").asText());
        assertThat(invitation.get("status").asText()).isEqualTo("ACTIVE");
        assertThat(invitation.get("maxReferrals").asInt()).isEqualTo(5);
        assertThat(invitation.get("usedSlots").asInt()).isZero();
        assertThat(invitation.get("remainingSlots").asInt()).isEqualTo(5);
        var created = Instant.parse(invitation.get("createdAt").asText());
        assertThat(Instant.parse(invitation.get("expiresAt").asText())).isCloseTo(created.plus(Duration.ofDays(15)), within(1, java.time.temporal.ChronoUnit.SECONDS));
    }

    @Test
    void theTokenNeverContainsTheCustomerIdentifier() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");

        var token = createInvitation(inviter).get("token").asText();

        var decoded = java.util.Base64.getUrlDecoder().decode(token);
        assertThat(token).doesNotContain(inviter.toString());
        assertThat(new String(decoded, java.nio.charset.StandardCharsets.ISO_8859_1)).doesNotContain(inviter.toString());
        var inviterBytes = java.nio.ByteBuffer.allocate(16).putLong(inviter.getMostSignificantBits()).putLong(inviter.getLeastSignificantBits()).array();
        assertThat(java.util.Arrays.copyOfRange(decoded, 0, 16)).isNotEqualTo(inviterBytes);
    }

    @Test
    void askingAgainWhileTheInvitationIsActiveShowsTheSameQrCode() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");

        var first = createInvitation(inviter);
        var second = createInvitation(inviter);
        var overview = body(getAs(bearer(inviter), CUSTOMER + "/invitation").andExpect(status().isOk()));

        assertThat(second.get("id").asText()).isEqualTo(first.get("id").asText());
        assertThat(second.get("token").asText()).isEqualTo(first.get("token").asText());
        assertThat(overview.get("invitation").get("token").asText()).isEqualTo(first.get("token").asText());
        assertThat(overview.get("unlocked").asBoolean()).isTrue();
        assertThat(overview.get("nextInvitationAt").isNull()).isTrue();
    }

    @Test
    void theOverviewTellsTheAppEveryLimitSoNothingIsHardcodedThere() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        enablePolicies();

        getAs(bearer(inviter), CUSTOMER + "/invitation")
            .andExpect(jsonPath("$.limits.maxReferrals").value(5))
            .andExpect(jsonPath("$.limits.validityDays").value(15))
            .andExpect(jsonPath("$.limits.cooldownDays").value(15))
            .andExpect(jsonPath("$.inviterReward.kind").value("FIXED"))
            .andExpect(jsonPath("$.inviterReward.value").value(1000))
            .andExpect(jsonPath("$.inviterReward.minimumOrderMinorUnits").value(3000))
            .andExpect(jsonPath("$.inviterReward.validDays").value(30))
            .andExpect(jsonPath("$.inviteeReward.value").value(500))
            .andExpect(jsonPath("$.inviteeReward.validDays").value(14));
    }

    @Test
    void withoutAPolicyNoRewardIsAdvertised() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");

        getAs(bearer(inviter), CUSTOMER + "/invitation")
            .andExpect(jsonPath("$.inviterReward").doesNotExist()).andExpect(jsonPath("$.inviteeReward").doesNotExist());
    }

    @Test
    void anExpiredInvitationIsClosedAndANewOneCanBeCreatedOnceFifteenDaysHavePassed() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var old = UUID.fromString(createInvitation(inviter).get("id").asText());
        referralSeed.ageInvitation(old, 16);

        var overview = body(getAs(bearer(inviter), CUSTOMER + "/invitation").andExpect(status().isOk()));
        assertThat(overview.get("invitation").isNull()).isTrue();
        assertThat(overview.get("nextInvitationAt").isNull()).isTrue();
        assertThat(referralSeed.invitationStatus(old)).isEqualTo("EXPIRED");

        var fresh = createInvitation(inviter);
        assertThat(fresh.get("id").asText()).isNotEqualTo(old.toString());
        assertThat(fresh.get("status").asText()).isEqualTo("ACTIVE");
    }

    @Test
    void aCustomerCannotCreateAnotherInvitationBeforeFifteenDaysEvenIfTheFirstWasClosed() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var first = UUID.fromString(createInvitation(inviter).get("id").asText());
        referralSeed.ageInvitation(first, 5);
        referralSeed.setInvitationStatus(first, "REVOKED");

        var refused = body(postAs(bearer(inviter), CUSTOMER + "/invitation", "")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_COOLDOWN")));

        assertThat(Instant.parse(refused.get("nextInvitationAt").asText()))
            .isCloseTo(Instant.now().plus(Duration.ofDays(10)), within(1, java.time.temporal.ChronoUnit.MINUTES));
        var overview = body(getAs(bearer(inviter), CUSTOMER + "/invitation"));
        assertThat(overview.get("nextInvitationAt").isNull()).isFalse();
    }

    @Test
    void aUsedUpInvitationDoesNotResetTheWait() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var first = UUID.fromString(createInvitation(inviter).get("id").asText());
        referralSeed.ageInvitation(first, 3);
        referralSeed.setInvitationStatus(first, "EXHAUSTED");

        postAs(bearer(inviter), CUSTOMER + "/invitation", "")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("REFERRAL_COOLDOWN"));
    }

    @Test
    void twoCustomersEachHaveTheirOwnInvitation() throws Exception {
        var awa = inviterWithDeliveredOrder("Awa");
        var moussa = inviterWithDeliveredOrder("Moussa");

        var first = createInvitation(awa);
        var second = createInvitation(moussa);

        assertThat(first.get("id").asText()).isNotEqualTo(second.get("id").asText());
        assertThat(first.get("token").asText()).isNotEqualTo(second.get("token").asText());
    }

    @Test
    void theFirstDeliveredOrderUnlocksOnceAndNotifiesOnce() throws Exception {
        var customer = newCustomer("Awa");

        unlock.customerReceivedAnOrder(customer);
        unlock.customerReceivedAnOrder(customer);
        unlock.customerReceivedAnOrder(customer);

        assertThat(referralSeed.unlocks(customer)).isEqualTo(1);
    }
}
