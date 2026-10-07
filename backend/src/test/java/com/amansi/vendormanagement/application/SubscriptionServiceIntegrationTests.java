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
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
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

        var detail = subscriptions.recordPayment(business, 1, "OM-5001");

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

        subscriptions.recordPayment(business, 1, "OM-5002");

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

        var detail = subscriptions.recordPayment(business, 3, "OM-5003");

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

        assertThatThrownBy(() -> subscriptions.recordPayment(business, 1, "OM-5004"))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThat(subscriptions.detail(business).payments()).isEmpty();
    }
}
