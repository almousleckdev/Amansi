package com.amansi.referrals.interfaces;

import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

import static org.assertj.core.api.Assertions.assertThat;

class ReferralConcurrencyIntegrationTests extends ReferralTestBase {

    private <T> List<T> inParallel(List<Callable<T>> tasks) throws Exception {
        var pool = Executors.newFixedThreadPool(tasks.size());
        try {
            var ready = new CountDownLatch(tasks.size());
            var go = new CountDownLatch(1);
            var futures = new ArrayList<Future<T>>();
            for (var task : tasks) {
                futures.add(pool.submit(() -> {
                    ready.countDown();
                    go.await();
                    return task.call();
                }));
            }
            ready.await();
            go.countDown();
            var results = new ArrayList<T>();
            for (var future : futures) {
                results.add(future.get());
            }
            return results;
        } finally {
            pool.shutdownNow();
        }
    }

    private int statusOf(String authorization, String token) throws Exception {
        return postAs(authorization, CUSTOMER + "/attach", "{\"token\":\"%s\"}".formatted(token)).andReturn().getResponse().getStatus();
    }

    @Test
    void eightFriendsRacingForFiveSlotsGetExactlyFive() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var invitation = createInvitation(inviter);
        var token = invitation.get("token").asText();
        var friends = new ArrayList<UUID>();
        for (int i = 0; i < 8; i++) {
            friends.add(newCustomer("Friend" + i));
        }
        List<Callable<Integer>> tasks = friends.stream().map(this::bearer).<Callable<Integer>>map(session -> () -> statusOf(session, token)).toList();

        var statuses = inParallel(tasks);

        assertThat(statuses.stream().filter(code -> code == 200).count()).isEqualTo(5);
        assertThat(statuses.stream().filter(code -> code == 409).count()).isEqualTo(3);
        assertThat(referralSeed.referralsOf(UUID.fromString(invitation.get("id").asText()))).isEqualTo(5);
        assertThat(referralSeed.invitationStatus(UUID.fromString(invitation.get("id").asText()))).isEqualTo("EXHAUSTED");
    }

    @Test
    void theSameFriendScanningManyTimesAtOnceJoinsOnce() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var invitation = createInvitation(inviter);
        var token = invitation.get("token").asText();
        var session = bearer(newCustomer("Moussa"));
        List<Callable<Integer>> tasks = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            tasks.add(() -> statusOf(session, token));
        }

        var statuses = inParallel(tasks);

        assertThat(statuses.stream().filter(code -> code == 200).count()).isEqualTo(1);
        assertThat(statuses.stream().filter(code -> code == 409).count()).isEqualTo(5);
        assertThat(referralSeed.referralsOf(UUID.fromString(invitation.get("id").asText()))).isEqualTo(1);
    }

    @Test
    void oneFriendUsingTwoDifferentInvitationsAtOnceIsReferredByOnlyOne() throws Exception {
        var awa = inviterWithDeliveredOrder("Awa");
        var fanta = inviterWithDeliveredOrder("Fanta");
        var awaInvitation = createInvitation(awa);
        var fantaInvitation = createInvitation(fanta);
        var session = bearer(newCustomer("Moussa"));
        List<Callable<Integer>> tasks = List.of(
            () -> statusOf(session, awaInvitation.get("token").asText()),
            () -> statusOf(session, fantaInvitation.get("token").asText()));

        var statuses = inParallel(tasks);

        assertThat(statuses.stream().filter(code -> code == 200).count()).isEqualTo(1);
        var total = referralSeed.referralsOf(UUID.fromString(awaInvitation.get("id").asText()))
            + referralSeed.referralsOf(UUID.fromString(fantaInvitation.get("id").asText()));
        assertThat(total).isEqualTo(1);
    }

    @Test
    void manyRequestsToQualifyTheSameFriendAtOnceRewardEachSideExactlyOnce() throws Exception {
        enablePolicies();
        var inviter = inviterWithDeliveredOrder("Awa");
        var friend = newCustomer("Moussa");
        var referral = attachedReferral(friend, createInvitation(inviter).get("token").asText());
        deliveredOrderOf(friend, 6_000);
        List<Callable<Boolean>> tasks = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            tasks.add(() -> {
                qualification.reevaluate(friend);
                return true;
            });
        }

        inParallel(tasks);

        assertThat(referralSeed.referralStatus(referral)).isEqualTo("REWARDED");
        assertThat(referralSeed.rewardCount(referral)).isEqualTo(2);
        assertThat(referralSeed.couponsHeldBy(inviter)).isEqualTo(1);
        assertThat(referralSeed.couponsHeldBy(friend)).isEqualTo(1);
        assertThat(referralSeed.eventCount(referral, "QUALIFIED")).isEqualTo(1);
        assertThat(referralSeed.eventCount(referral, "REWARDED")).isEqualTo(1);
        assertThat(referralSeed.eventCount(referral, "REWARD_ISSUED")).isEqualTo(2);
    }

    @Test
    void theEventListenerAndTheMaintenanceJobRacingStillRewardOnce() throws Exception {
        enablePolicies();
        var inviter = inviterWithDeliveredOrder("Awa");
        var friend = newCustomer("Moussa");
        var referral = attachedReferral(friend, createInvitation(inviter).get("token").asText());
        deliveredOrderOf(friend, 6_000);
        List<Callable<Boolean>> tasks = List.of(
            () -> {
                qualification.reevaluate(friend);
                return true;
            },
            () -> {
                maintenance.run();
                return true;
            },
            () -> {
                qualification.reevaluate(friend);
                return true;
            });

        inParallel(tasks);

        assertThat(referralSeed.rewardCount(referral)).isEqualTo(2);
        assertThat(referralSeed.couponsHeldBy(inviter)).isEqualTo(1);
    }

    @Test
    void manyRequestsToCreateAnInvitationAtOnceCreateOne() throws Exception {
        var inviter = inviterWithDeliveredOrder("Awa");
        var session = bearer(inviter);
        List<Callable<String>> tasks = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            tasks.add(() -> postAs(session, CUSTOMER + "/invitation", "").andReturn().getResponse().getContentAsString());
        }

        var responses = inParallel(tasks);

        var ids = responses.stream().map(response -> {
            try {
                return objectMapper.readTree(response).get("id").asText();
            } catch (Exception failure) {
                throw new IllegalStateException(response, failure);
            }
        }).distinct().toList();
        assertThat(ids).hasSize(1);
    }
}
