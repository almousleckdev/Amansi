package com.amansi.vendormanagement.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.domain.SubscriptionFilter;
import com.amansi.vendormanagement.domain.SubscriptionStatus;
import org.assertj.core.api.ThrowableAssert;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@RecordApplicationEvents
@Import(MutableClockConfiguration.class)
class SubscriptionServiceIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = MutableClockConfiguration.START;
    private static final Duration GRACE = Duration.ofDays(3);

    @Autowired
    SubscriptionService subscriptions;

    @Autowired
    VendorApplicationReviewService review;

    @Autowired
    StorefrontLocationQueryService storefront;

    @Autowired
    MutableClock clock;

    @Autowired
    ApplicationEvents published;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        clock.advance(Duration.between(clock.instant(), NOW));
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(
            Permission.SUBSCRIPTION_READ, Permission.SUBSCRIPTION_MANAGE, Permission.BUSINESS_APPROVE,
            Permission.BUSINESS_REACTIVATE, Permission.BUSINESS_SUSPEND, Permission.BUSINESS_READ)));
    }

    @AfterEach
    void clear() {
        AdminActorContext.clear();
    }

    private UUID restaurantDue(String name, Instant dueAt) {
        var business = seed.business(name, "ACTIVE");
        seed.subscription(business, dueAt);
        return business;
    }

    @Test
    void approvingARestaurantStartsItsSubscriptionDueInAMonth() {
        var business = seed.business("Chez Awa", "PENDING_REVIEW");

        review.approve(business);

        var detail = subscriptions.detail(business);
        assertThat(detail.subscription().monthlyFee().amountMinorUnits()).isEqualTo(10_000);
        assertThat(detail.subscription().dueAt()).isEqualTo(Instant.parse("2026-10-26T12:00:00Z"));
        assertThat(detail.subscription().status()).isEqualTo(SubscriptionStatus.CURRENT);
        assertThat(seed.businessStatus(business)).isEqualTo("ACTIVE");
    }

    @Test
    void aRestaurantStillInItsGracePeriodIsNotSuspended() {
        var inGrace = restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(2)));
        var current = restaurantDue("Chez Bakary", NOW.plus(Duration.ofDays(5)));

        var suspended = subscriptions.enforce();

        assertThat(suspended).isZero();
        assertThat(seed.businessStatus(inGrace)).isEqualTo("ACTIVE");
        assertThat(seed.businessStatus(current)).isEqualTo("ACTIVE");
    }

    @Test
    void aRestaurantUnpaidAfterTheThreeDayGraceIsSuspendedByTheBackend() {
        var lapsed = restaurantDue("Chez Awa", NOW.minus(GRACE).minusSeconds(1));
        var onTheEdge = restaurantDue("Chez Bakary", NOW.minus(GRACE).plusSeconds(1));

        var suspended = subscriptions.enforce();

        assertThat(suspended).isEqualTo(1);
        assertThat(seed.businessStatus(lapsed)).isEqualTo("SUSPENDED");
        assertThat(seed.businessStatus(onTheEdge)).isEqualTo("ACTIVE");
        var detail = subscriptions.detail(lapsed).subscription();
        assertThat(detail.suspendedForNonPayment()).isTrue();
        assertThat(detail.status()).isEqualTo(SubscriptionStatus.LAPSED);
    }

    @Test
    void theJobIsSafeToRunTwice() {
        restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(10)));

        assertThat(subscriptions.enforce()).isEqualTo(1);
        assertThat(subscriptions.enforce()).isZero();
    }

    @Test
    void aLapsedRestaurantCannotTakeOrdersEvenBeforeTheJobHasRun() {
        var business = restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(5)));
        var location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");

        var view = storefront.find(location, null).orElseThrow();

        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("BUSINESS_NOT_ACTIVE");
    }

    @Test
    void aRestaurantInGraceCanStillTakeOrders() {
        var business = restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(1)));
        var location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");

        assertThat(storefront.find(location, null).orElseThrow().canOrder()).isTrue();
    }

    @Test
    void recordingThePaymentReactivatesARestaurantSuspendedForNonPayment() {
        var business = restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(10)));
        subscriptions.enforce();
        assertThat(seed.businessStatus(business)).isEqualTo("SUSPENDED");

        var detail = subscriptions.recordPayment(business, 1, "OM-5001", null);

        assertThat(seed.businessStatus(business)).isEqualTo("ACTIVE");
        assertThat(detail.subscription().status()).isEqualTo(SubscriptionStatus.CURRENT);
        assertThat(detail.subscription().suspendedForNonPayment()).isFalse();
        assertThat(detail.subscription().dueAt()).isEqualTo(Instant.parse("2026-10-26T12:00:00Z"));
        assertThat(detail.payments()).singleElement().satisfies(payment -> {
            assertThat(payment.amountMinorUnits()).isEqualTo(10_000);
            assertThat(payment.reference()).isEqualTo("OM-5001");
        });
    }

    @Test
    void aRestaurantSuspendedByAnAdminForAnotherReasonStaysSuspendedWhenItPays() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        review.suspend(business, "Hygiene complaint");

        subscriptions.recordPayment(business, 1, "OM-5002", null);

        assertThat(seed.businessStatus(business)).isEqualTo("SUSPENDED");
    }

    @Test
    void anAdminCannotReactivateARestaurantWhoseSubscriptionIsUnpaid() {
        var business = restaurantDue("Chez Awa", NOW.minus(Duration.ofDays(10)));
        subscriptions.enforce();

        assertThatThrownBy(() -> review.reactivate(business)).isInstanceOf(ConflictException.class);
        assertThat(seed.businessStatus(business)).isEqualTo("SUSPENDED");
    }

    @Test
    void payingSeveralMonthsAtOnceCoversThemAll() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));

        var detail = subscriptions.recordPayment(business, 3, "OM-5003", null);

        assertThat(detail.payments().getFirst().amountMinorUnits()).isEqualTo(30_000);
        assertThat(detail.subscription().dueAt()).isEqualTo(Instant.parse("2027-01-01T12:00:00Z"));
    }

    @Test
    void theAdminListFiltersByStatusAndName() {
        restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        restaurantDue("Chez Bakary", NOW.minus(Duration.ofDays(1)));
        restaurantDue("Maison Kone", NOW.minus(Duration.ofDays(9)));

        var lapsed = subscriptions.list(new SubscriptionFilter(SubscriptionStatus.LAPSED, null), PageRequest.of(0, 20, 100));
        var grace = subscriptions.list(new SubscriptionFilter(SubscriptionStatus.GRACE, null), PageRequest.of(0, 20, 100));
        var named = subscriptions.list(new SubscriptionFilter(null, "chez"), PageRequest.of(0, 20, 100));

        assertThat(lapsed.items()).extracting(item -> item.businessName()).containsExactly("Maison Kone");
        assertThat(grace.items()).extracting(item -> item.businessName()).containsExactly("Chez Bakary");
        assertThat(named.total()).isEqualTo(2);
    }

    @Test
    void recordingAPaymentNeedsThePermissionToManageSubscriptions() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.SUBSCRIPTION_READ)));

        assertThatThrownBy(() -> subscriptions.recordPayment(business, 1, "OM-5004", null))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThat(subscriptions.detail(business).payments()).isEmpty();
    }

    @Test
    void theSameRequestSentAgainRecordsOnePaymentOneEventAndOneAuditEntry() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        var requestId = UUID.randomUUID();

        var first = subscriptions.recordPayment(business, 1, "OM-6001", requestId);
        var again = subscriptions.recordPayment(business, 1, "OM-6001", requestId);

        assertThat(again).isEqualTo(first);
        assertThat(again.payments()).hasSize(1);
        assertThat(published.stream(SubscriptionPaymentRecorded.class)).hasSize(1);
        assertThat(seed.auditEntries("SUBSCRIPTION_PAYMENT_RECORDED", business)).isEqualTo(1);
    }

    @Test
    void theSameRequestSentTwiceAtTheSameMomentRecordsOnePayment() throws Exception {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        var requestId = UUID.randomUUID();
        var admin = new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.SUBSCRIPTION_MANAGE));
        var ready = new CountDownLatch(2);
        var go = new CountDownLatch(1);
        Callable<Integer> attempt = () -> {
            AdminActorContext.set(admin);
            try {
                ready.countDown();
                go.await();
                return subscriptions.recordPayment(business, 1, "OM-6002", requestId).payments().size();
            } finally {
                AdminActorContext.clear();
            }
        };

        try (var executor = Executors.newFixedThreadPool(2)) {
            var first = executor.submit(attempt);
            var second = executor.submit(attempt);
            ready.await();
            go.countDown();
            assertThat(List.of(first.get(), second.get())).containsExactly(1, 1);
        }

        var detail = subscriptions.detail(business);
        assertThat(detail.payments()).hasSize(1);
        assertThat(detail.subscription().dueAt()).isEqualTo(Instant.parse("2026-11-01T12:00:00Z"));
    }

    @Test
    void aRequestIdReusedForAnotherPaymentIsRefused() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        var requestId = UUID.randomUUID();
        subscriptions.recordPayment(business, 1, "OM-6003", requestId);

        assertRefused(() -> subscriptions.recordPayment(business, 2, "OM-6003", requestId), "REQUEST_ALREADY_USED");
        assertRefused(() -> subscriptions.recordPayment(business, 1, "OM-6004", requestId), "REQUEST_ALREADY_USED");
        assertThat(subscriptions.detail(business).payments()).hasSize(1);
    }

    @Test
    void aReferenceAlreadyUsedByTheRestaurantIsRefusedWhateverItsCapitalsAndSpaces() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        subscriptions.recordPayment(business, 1, "Cash January 2027", UUID.randomUUID());

        assertRefused(
            () -> subscriptions.recordPayment(business, 1, " cash  JANUARY 2027 ", UUID.randomUUID()), "PAYMENT_REFERENCE_USED");
        assertRefused(() -> subscriptions.recordPayment(business, 1, "cash january 2027", null), "PAYMENT_REFERENCE_USED");
        assertThat(subscriptions.detail(business).payments()).hasSize(1);
    }

    @Test
    void theRefusalOfAUsedReferenceNamesThePaymentThatHasIt() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        subscriptions.recordPayment(business, 2, "OM-6005", UUID.randomUUID());

        assertThatThrownBy(() -> subscriptions.recordPayment(business, 1, "OM-6005", UUID.randomUUID()))
            .hasMessageContaining("20000 XOF").hasMessageContaining("2026-09-26");
    }

    @Test
    void aReferenceRecordedBeforeTheRuleExistedIsAlsoRefused() {
        var business = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        subscriptions.recordPayment(business, 1, "OM-6006", null);
        seed.forgetPaymentReferenceKeys(business);

        assertRefused(() -> subscriptions.recordPayment(business, 1, "OM-6006", UUID.randomUUID()), "PAYMENT_REFERENCE_USED");
    }

    @Test
    void anotherRestaurantMayUseTheSameReferenceAndTheSameRequestId() {
        var awa = restaurantDue("Chez Awa", NOW.plus(Duration.ofDays(5)));
        var bakary = restaurantDue("Chez Bakary", NOW.plus(Duration.ofDays(5)));
        var requestId = UUID.randomUUID();

        subscriptions.recordPayment(awa, 1, "cash", requestId);
        var detail = subscriptions.recordPayment(bakary, 1, "cash", requestId);

        assertThat(detail.subscription().businessId()).isEqualTo(bakary);
        assertThat(detail.payments()).singleElement().satisfies(payment -> assertThat(payment.businessId()).isEqualTo(bakary));
    }

    private static void assertRefused(ThrowableAssert.ThrowingCallable call, String code) {
        assertThatThrownBy(call).isInstanceOfSatisfying(
            ConflictException.class, refusal -> assertThat(refusal.code()).isEqualTo(code));
    }
}
