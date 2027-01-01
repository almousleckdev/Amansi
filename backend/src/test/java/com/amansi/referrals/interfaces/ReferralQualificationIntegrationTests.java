package com.amansi.referrals.interfaces;

import com.amansi.cartordering.application.OrderPaid;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.promotions.application.PricingRequest;
import com.amansi.promotions.application.PricingService;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.domain.CouponRejection;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.JsonNode;

import java.util.Set;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ReferralQualificationIntegrationTests extends ReferralTestBase {

    @Autowired PricingService pricing;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;

    UUID inviter;
    UUID friend;
    UUID referral;

    @BeforeEach
    void friendJoinsThroughAnInvitation() throws Exception {
        inviter = inviterWithDeliveredOrder("Awa");
        friend = newCustomer("Moussa");
        referral = attachedReferral(friend, createInvitation(inviter).get("token").asText());
    }

    private String referralStatus() {
        return referralSeed.referralStatus(referral);
    }

    @Test
    void aPaidOrderInProgressRegistersTheReferralAndCancellingItPutsItBackToPending() throws Exception {
        var order = orderOf(friend, "PLACED");
        referralSeed.markPaidInProgress(order);

        qualification.reevaluate(friend);
        assertThat(referralStatus()).isEqualTo("REGISTERED");

        referralSeed.markCancelled(order);
        qualification.reevaluate(friend);
        assertThat(referralStatus()).isEqualTo("PENDING");
    }

    @Test
    void anUnpaidOrderDoesNotRegisterAnything() {
        orderOf(friend, "PENDING_PAYMENT");

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("PENDING");
    }

    @Test
    void aCancelledOrFailedOrderNeverQualifiesAndNothingIsIssued() throws Exception {
        enablePolicies();
        referralSeed.markCancelled(orderOf(friend, "PLACED"));
        orderOf(friend, "REJECTED");

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("PENDING");
        assertThat(referralSeed.rewardCount(referral)).isZero();
        assertThat(referralSeed.couponsHeldBy(inviter)).isZero();
        assertThat(referralSeed.couponsHeldBy(friend)).isZero();
    }

    @Test
    void theFirstDeliveredOrderQualifiesTheReferralAndRewardsBothSidesOnce() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("REWARDED");
        assertThat(referralSeed.rewardCount(referral)).isEqualTo(2);
        assertThat(referralSeed.couponsHeldBy(inviter)).isEqualTo(1);
        assertThat(referralSeed.couponsHeldBy(friend)).isEqualTo(1);
    }

    @Test
    void evaluatingAgainOrDeliveringMoreOrdersNeverRewardsTwice() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);
        qualification.reevaluate(friend);
        deliveredOrderOf(friend, 9_000);
        qualification.reevaluate(friend);
        maintenance.run();

        assertThat(referralStatus()).isEqualTo("REWARDED");
        assertThat(referralSeed.rewardCount(referral)).isEqualTo(2);
        assertThat(referralSeed.couponsHeldBy(inviter)).isEqualTo(1);
        assertThat(referralSeed.couponsHeldBy(friend)).isEqualTo(1);
        assertThat(referralSeed.eventCount(referral, "QUALIFIED")).isEqualTo(1);
        assertThat(referralSeed.eventCount(referral, "REWARDED")).isEqualTo(1);
    }

    @Test
    void withoutAPolicyTheReferralQualifiesButWaitsAndIsRewardedAsSoonAsTheAdminSetsOne() throws Exception {
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);
        assertThat(referralStatus()).isEqualTo("QUALIFIED");
        assertThat(referralSeed.rewardCount(referral)).isZero();

        savePolicy("INVITER", true, 1_000, 3_000, 30);
        assertThat(referralStatus()).isEqualTo("QUALIFIED");
        assertThat(referralSeed.rewardCount(referral)).isZero();

        savePolicy("INVITEE", true, 500, 2_000, 14);

        assertThat(referralStatus()).isEqualTo("REWARDED");
        assertThat(referralSeed.rewardCount(referral)).isEqualTo(2);
    }

    @Test
    void theMaintenanceJobAlsoPicksUpAWaitingReferral() throws Exception {
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);
        savePolicy("INVITER", true, 1_000, 3_000, 30);
        maintenance.run();
        assertThat(referralStatus()).isEqualTo("QUALIFIED");

        savePolicy("INVITEE", false, 500, 2_000, 14);
        maintenance.run();

        assertThat(referralStatus()).isEqualTo("REWARDED");
        assertThat(referralSeed.rewardCount(referral)).isEqualTo(1);
        assertThat(referralSeed.couponsHeldBy(friend)).isZero();
    }

    @Test
    void aDisabledInviterPolicyKeepsTheReferralQualifiedAndRewardsNobody() throws Exception {
        savePolicy("INVITER", false, 1_000, 3_000, 30);
        savePolicy("INVITEE", true, 500, 2_000, 14);
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("QUALIFIED");
        assertThat(referralSeed.rewardCount(referral)).isZero();
    }

    @Test
    void aDisabledInviteePolicyStillRewardsTheInviter() throws Exception {
        savePolicy("INVITER", true, 1_000, 3_000, 30);
        savePolicy("INVITEE", false, 500, 2_000, 14);
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("REWARDED");
        assertThat(referralSeed.couponsHeldBy(inviter)).isEqualTo(1);
        assertThat(referralSeed.couponsHeldBy(friend)).isZero();
    }

    @Test
    void aFriendWhoOrdersTooLateGetsNoReward() throws Exception {
        enablePolicies();
        referralSeed.ageReferral(referral, 31);
        deliveredOrderOf(friend, 6_000);

        qualification.reevaluate(friend);

        assertThat(referralStatus()).isEqualTo("EXPIRED");
        assertThat(referralSeed.rewardCount(referral)).isZero();
        assertThat(referralSeed.couponsHeldBy(inviter)).isZero();
    }

    @Test
    void theRewardCouponsCarryTheConfiguredTermsAndShowInBothWallets() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);

        var inviterRewards = body(getAs(bearer(inviter), CUSTOMER + "/rewards").andExpect(status().isOk()));
        var friendRewards = body(getAs(bearer(friend), CUSTOMER + "/rewards").andExpect(status().isOk()));

        assertThat(inviterRewards).hasSize(1);
        var mine = inviterRewards.get(0);
        assertThat(mine.get("side").asText()).isEqualTo("INVITER");
        assertThat(mine.get("code").asText()).matches("RF[A-Z0-9]{8}");
        assertThat(mine.get("kind").asText()).isEqualTo("FIXED");
        assertThat(mine.get("value").asLong()).isEqualTo(1_000);
        assertThat(mine.get("minimumOrderMinorUnits").asLong()).isEqualTo(3_000);
        assertThat(mine.get("state").asText()).isEqualTo("AVAILABLE");
        assertThat(java.time.Instant.parse(mine.get("validUntil").asText()))
            .isCloseTo(java.time.Instant.now().plus(java.time.Duration.ofDays(30)), org.assertj.core.api.Assertions.within(1, java.time.temporal.ChronoUnit.MINUTES));
        assertThat(friendRewards).hasSize(1);
        assertThat(friendRewards.get(0).get("side").asText()).isEqualTo("INVITEE");
        assertThat(friendRewards.get(0).get("value").asLong()).isEqualTo(500);
        assertThat(friendRewards.get(0).get("code").asText()).isNotEqualTo(mine.get("code").asText());
    }

    @Test
    void theInvitersHistoryShowsTheRewardAndTheFriendSeesTheirOwn() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);

        getAs(bearer(inviter), CUSTOMER).andExpect(jsonPath("$.items[0].status").value("REWARDED"))
            .andExpect(jsonPath("$.items[0].reward.side").value("INVITER")).andExpect(jsonPath("$.items[0].reward.value").value(1000));
        getAs(bearer(friend), CUSTOMER + "/me").andExpect(jsonPath("$.status").value("REWARDED"))
            .andExpect(jsonPath("$.myReward.side").value("INVITEE"));
    }

    @Test
    void aRewardCouponWorksForItsOwnerOnlyAndOnlyOnce() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);
        var code = body(getAs(bearer(inviter), CUSTOMER + "/rewards")).get(0).get("code").asText();

        var owner = pricing.price(new PricingRequest(inviter, false, businessId, locationId, dishAt(5_000), 1_000, 750, List.of(code)));
        var stranger = pricing.price(new PricingRequest(friend, false, businessId, locationId, dishAt(5_000), 1_000, 750, List.of(code)));
        var belowMinimum = pricing.price(new PricingRequest(inviter, false, businessId, locationId, dishAt(2_000), 1_000, 300, List.of(code)));

        assertThat(owner.totalDiscount()).isEqualTo(1_000);
        assertThat(owner.platformFunded()).isEqualTo(1_000);
        assertThat(owner.vendorFunded()).isZero();
        assertThat(stranger.totalDiscount()).isZero();
        assertThat(stranger.rejectedCodes()).singleElement().satisfies(rejected -> {
            assertThat(rejected.code()).isEqualTo(code);
            assertThat(rejected.reason()).isEqualTo(CouponRejection.UNKNOWN_CODE);
        });
        assertThat(belowMinimum.totalDiscount()).isZero();
        assertThat(belowMinimum.rejectedCodes()).singleElement().satisfies(rejected -> assertThat(rejected.reason()).isEqualTo(CouponRejection.MIN_ORDER_NOT_MET));
    }

    @Test
    void theAdminCouponListNeverShowsPersonalReferralCoupons() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);
        var promotionsAdmin = new com.amansi.testsupport.AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock)
            .bearerWith(java.util.Set.of(com.amansi.platformadmin.domain.Permission.PROMOTION_READ));

        getAs(promotionsAdmin, ADMIN + "/coupons").andExpect(status().isOk()).andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void thePaidOrderEventRegistersTheReferralThroughTheListener() throws Exception {
        var order = orderOf(friend, "PLACED");
        referralSeed.markPaidInProgress(order);

        transaction.executeWithoutResult(s -> events.publishEvent(new OrderPaid(friend, businessId, order, "AMS-1")));

        await(() -> "REGISTERED".equals(referralStatus()));
    }

    @Test
    void theDeliveredEventQualifiesAndRewardsThroughTheListenerAndUnlocksTheFriend() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);

        transaction.executeWithoutResult(s ->
            events.publishEvent(new OrderStatusChanged(friend, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.DELIVERED, null)));

        await(() -> "REWARDED".equals(referralStatus()));
        assertThat(referralSeed.unlocks(friend)).isEqualTo(1);
    }

    @Test
    void aCancelledEventPutsAnInProgressReferralBackThroughTheListener() throws Exception {
        var order = orderOf(friend, "PLACED");
        referralSeed.markPaidInProgress(order);
        qualification.reevaluate(friend);
        assertThat(referralStatus()).isEqualTo("REGISTERED");
        referralSeed.markCancelled(order);

        transaction.executeWithoutResult(s ->
            events.publishEvent(new OrderStatusChanged(friend, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.CANCELLED, "changed my mind")));

        await(() -> "PENDING".equals(referralStatus()));
    }

    @Test
    void aCustomerWhoWasNeverReferredIsIgnored() {
        var stranger = newCustomer("Stranger");
        deliveredOrderOf(stranger, 6_000);

        qualification.reevaluate(stranger);

        assertThat(referralSeed.couponsHeldBy(stranger)).isZero();
    }

    @Test
    void theAdminCanSeeTheWholeAuditTrailOfAReferral() throws Exception {
        enablePolicies();
        deliveredOrderOf(friend, 6_000);
        qualification.reevaluate(friend);

        JsonNode events = body(getAs(adminReader, ADMIN + "/referrals/" + referral + "/events").andExpect(status().isOk()));

        var types = events.findValuesAsString("type");
        assertThat(types).containsSubsequence("ATTACHED", "QUALIFIED", "REWARD_ISSUED", "REWARD_ISSUED", "REWARDED");
    }

    private static List<OrderedDish> dishAt(long price) {
        return List.of(new OrderedDish(UUID.randomUUID(), Set.of(), 1, price));
    }
}
