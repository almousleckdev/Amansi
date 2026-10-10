package com.amansi.referrals.interfaces;

import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.AdminTokens;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ReferralAdminIntegrationTests extends ReferralTestBase {

    @Autowired JdbcTemplate jdbc;
    @Autowired @Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc;

    private String adminWith(Permission... permissions) {
        return new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock).bearerWith(Set.of(permissions));
    }

    private static final String POLICY_BODY = "{\"enabled\":true,\"kind\":\"FIXED\",\"value\":1000,\"minimumOrderMinorUnits\":3000,\"validDays\":30}";

    @Test
    void theAdminRoutesNeedAnAdministrator() throws Exception {
        mockMvc.perform(get(ADMIN + "/referrals")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ADMIN + "/referral-reward-policy")).andExpect(status().isUnauthorized());
        getAs(bearer(newCustomer("Awa")), ADMIN + "/referrals").andExpect(status().isUnauthorized());
    }

    @Test
    void readingNeedsTheReadPermissionAndChangingNeedsTheManagePermission() throws Exception {
        var nothing = adminWith(Permission.ORDER_READ);

        getAs(nothing, ADMIN + "/referral-reward-policy").andExpect(status().isForbidden());
        getAs(nothing, ADMIN + "/referrals").andExpect(status().isForbidden());
        putAs(adminReader, ADMIN + "/referral-reward-policy/INVITER", POLICY_BODY).andExpect(status().isForbidden());
        postAs(adminReader, ADMIN + "/referrals/" + UUID.randomUUID() + "/reject", "{\"reason\":\"x\"}").andExpect(status().isForbidden());
        postAs(adminReader, ADMIN + "/referral-invitations/" + UUID.randomUUID() + "/revoke", "{\"reason\":\"x\"}").andExpect(status().isForbidden());
        getAs(adminReader, ADMIN + "/referral-reward-policy").andExpect(status().isOk());
        getAs(adminReader, ADMIN + "/referrals").andExpect(status().isOk());
    }

    @Test
    void nothingIsConfiguredAtFirst() throws Exception {
        getAs(adminReader, ADMIN + "/referral-reward-policy").andExpect(status().isOk())
            .andExpect(jsonPath("$.inviter").doesNotExist()).andExpect(jsonPath("$.invitee").doesNotExist());
    }

    @Test
    void savingAPolicyCreatesVersionOneAndEveryChangeIsANewVersion() throws Exception {
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", POLICY_BODY).andExpect(status().isOk())
            .andExpect(jsonPath("$.version").value(1)).andExpect(jsonPath("$.side").value("INVITER"))
            .andExpect(jsonPath("$.value").value(1000)).andExpect(jsonPath("$.enabled").value(true));

        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER",
            "{\"enabled\":true,\"kind\":\"PERCENTAGE\",\"value\":1500,\"maxDiscountMinorUnits\":2000,\"validDays\":10}")
            .andExpect(status().isOk()).andExpect(jsonPath("$.version").value(2)).andExpect(jsonPath("$.kind").value("PERCENTAGE"));

        getAs(adminReader, ADMIN + "/referral-reward-policy").andExpect(jsonPath("$.inviter.version").value(2))
            .andExpect(jsonPath("$.inviter.maxDiscountMinorUnits").value(2000)).andExpect(jsonPath("$.invitee").doesNotExist());
        assertThat(jdbc.queryForObject("select count(*) from referrals.reward_policy where side = 'INVITER'", Integer.class)).isEqualTo(2);
    }

    @Test
    void theTwoSidesHaveSeparateVersions() throws Exception {
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", POLICY_BODY).andExpect(jsonPath("$.version").value(1));
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITEE", POLICY_BODY).andExpect(jsonPath("$.version").value(1));
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITEE", POLICY_BODY).andExpect(jsonPath("$.version").value(2));

        getAs(adminReader, ADMIN + "/referral-reward-policy").andExpect(jsonPath("$.inviter.version").value(1))
            .andExpect(jsonPath("$.invitee.version").value(2));
    }

    @Test
    void invalidPoliciesAreRefused() throws Exception {
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", "{\"enabled\":true,\"kind\":\"FIXED\",\"value\":0,\"validDays\":30}")
            .andExpect(status().isBadRequest());
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", "{\"enabled\":true,\"kind\":\"PERCENTAGE\",\"value\":10001,\"validDays\":30}")
            .andExpect(status().isBadRequest());
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", "{\"enabled\":true,\"kind\":\"FIXED\",\"value\":500,\"validDays\":0}")
            .andExpect(status().isBadRequest());
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", "{\"enabled\":true,\"kind\":\"FIXED\",\"value\":500,\"validDays\":366}")
            .andExpect(status().isBadRequest());
        putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", "{\"kind\":\"FIXED\",\"value\":500,\"validDays\":30}")
            .andExpect(status().isBadRequest());
        putAs(adminManager, ADMIN + "/referral-reward-policy/SOMEONE", POLICY_BODY).andExpect(status().isBadRequest());
        assertThat(jdbc.queryForObject("select count(*) from referrals.reward_policy", Integer.class)).isZero();
    }

    @Test
    void everyPolicyChangeIsInTheAuditLog() throws Exception {
        var policy = body(putAs(adminManager, ADMIN + "/referral-reward-policy/INVITER", POLICY_BODY).andExpect(status().isOk()));

        var actions = adminJdbc.queryForList(
            "select action from platformadmin.audit_log where resource_id = ?", String.class, policy.get("id").asText());
        assertThat(actions).containsExactly("REFERRAL_REWARD_POLICY_SAVED");
    }

    @Test
    void theAdminSeesEveryReferralAndCanFilterByStatus() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var token = createInvitation(inviter).get("token").asText();
        var first = newCustomer("Moussa");
        var second = newCustomer("Fanta");
        attachedReferral(first, token);
        var secondReferral = attachedReferral(second, token);
        referralSeed.markPaidInProgress(orderOf(second, "PLACED"));
        qualification.reevaluate(second);

        getAs(adminReader, ADMIN + "/referrals").andExpect(status().isOk()).andExpect(jsonPath("$.total").value(2));
        getAs(adminReader, ADMIN + "/referrals?status=REGISTERED").andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].id").value(secondReferral.toString()))
            .andExpect(jsonPath("$.items[0].inviterName").value("Awa"))
            .andExpect(jsonPath("$.items[0].referredName").value("Fanta"));
        getAs(adminReader, ADMIN + "/referrals?inviterCustomerId=" + UUID.randomUUID()).andExpect(jsonPath("$.total").value(0));
        getAs(adminReader, ADMIN + "/referrals?page=1&size=1").andExpect(jsonPath("$.items.length()").value(1));
    }

    @Test
    void anAdminCanRejectAnOpenReferralWithAReasonAndItNeverQualifiesAfterwards() throws Exception {
        enablePolicies();
        var inviter = inviterWithDeliveredOrder("Awa");
        var friend = newCustomer("Moussa");
        var referral = attachedReferral(friend, createInvitation(inviter).get("token").asText());

        postAs(adminManager, ADMIN + "/referrals/" + referral + "/reject", "{\"reason\":\"two accounts, one person\"}").andExpect(status().isNoContent());
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);

        assertThat(referralSeed.referralStatus(referral)).isEqualTo("REJECTED");
        assertThat(referralSeed.rewardCount(referral)).isZero();
        assertThat(referralSeed.couponsHeldBy(inviter)).isZero();
        getAs(adminReader, ADMIN + "/referrals?status=REJECTED").andExpect(jsonPath("$.items[0].rejectionReason").value("two accounts, one person"));
        assertThat(referralSeed.eventCount(referral, "REJECTED")).isEqualTo(1);
    }

    @Test
    void rejectingNeedsAReasonAndCannotUndoAReward() throws Exception {
        enablePolicies();
        var inviter = inviterWithDeliveredOrder("Awa");
        var friend = newCustomer("Moussa");
        var referral = attachedReferral(friend, createInvitation(inviter).get("token").asText());

        postAs(adminManager, ADMIN + "/referrals/" + referral + "/reject", "{\"reason\":\"\"}").andExpect(status().isBadRequest());
        postAs(adminManager, ADMIN + "/referrals/" + referral + "/reject", "{}").andExpect(status().isBadRequest());
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);
        postAs(adminManager, ADMIN + "/referrals/" + referral + "/reject", "{\"reason\":\"too late\"}").andExpect(status().isConflict());
        postAs(adminManager, ADMIN + "/referrals/" + UUID.randomUUID() + "/reject", "{\"reason\":\"x\"}").andExpect(status().isNotFound());

        assertThat(referralSeed.referralStatus(referral)).isEqualTo("REWARDED");
    }

    @Test
    void aRevokedInvitationStopsTakingFriendsAndTheReasonIsKept() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var invitation = createInvitation(inviter);
        var id = UUID.fromString(invitation.get("id").asText());

        postAs(adminManager, ADMIN + "/referral-invitations/" + id + "/revoke", "{\"reason\":\"posted on a coupon site\"}").andExpect(status().isNoContent());

        attach(newCustomer("Moussa"), invitation.get("token").asText()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("REFERRAL_REVOKED"));
        assertThat(referralSeed.invitationStatus(id)).isEqualTo("REVOKED");
        assertThat(jdbc.queryForObject("select revoked_reason from referrals.invitation where id = ?", String.class, id))
            .isEqualTo("posted on a coupon site");
        postAs(adminManager, ADMIN + "/referral-invitations/" + id + "/revoke", "{\"reason\":\"again\"}").andExpect(status().isConflict());
        postAs(adminManager, ADMIN + "/referral-invitations/" + UUID.randomUUID() + "/revoke", "{\"reason\":\"x\"}").andExpect(status().isNotFound());
    }

    @Test
    void theEventsOfAnUnknownReferralAreNotFound() throws Exception {
        getAs(adminReader, ADMIN + "/referrals/" + UUID.randomUUID() + "/events").andExpect(status().isNotFound());
    }

    @Test
    void aPutWithoutABodyIsRefused() throws Exception {
        mockMvc.perform(put(ADMIN + "/referral-reward-policy/INVITER").header("Authorization", adminManager)).andExpect(status().isBadRequest());
        mockMvc.perform(post(ADMIN + "/referrals/" + UUID.randomUUID() + "/reject").header("Authorization", adminManager)).andExpect(status().isBadRequest());
    }
}
