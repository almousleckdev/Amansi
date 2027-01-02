package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.SubscriptionService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class VendorNotificationIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    VendorNotificationService notifications;

    @Autowired
    OrderPaymentService orderPayments;

    @Autowired
    SubscriptionService subscriptions;

    StorefrontSeed seed;
    UUID chezAwa;
    UUID location;
    UUID otherRestaurant;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        chezAwa = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(chezAwa, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        otherRestaurant = seed.business("Chez Moussa", "ACTIVE");
    }

    @AfterEach
    void clear() {
        TenantContext.clear();
        AdminActorContext.clear();
    }

    private <T> T as(UUID business, Supplier<T> action) {
        TenantContext.set(TenantId.of(business));
        try {
            return action.get();
        } finally {
            TenantContext.clear();
        }
    }

    private List<Notification> inboxOf(UUID business) {
        return as(business, () -> notifications.pageOf(PageRequest.of(0, 20, 50)).items());
    }

    private List<Notification> inboxWhenAtLeast(UUID business, int count) {
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        var inbox = inboxOf(business);
        while (inbox.size() < count && Instant.now().isBefore(deadline)) {
            try {
                Thread.sleep(100);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                break;
            }
            inbox = inboxOf(business);
        }
        return inbox;
    }

    @Test
    void aPaidOrderNotifiesOnlyTheRestaurantThatReceivedIt() {
        var order = seed.order(UUID.randomUUID(), chezAwa, location, "AMS-PAID0001", "PENDING_PAYMENT");

        orderPayments.markPaid(order);

        var inbox = inboxWhenAtLeast(chezAwa, 1);
        assertThat(inbox).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.NEW_ORDER);
            assertThat(notification.params()).containsEntry("orderReference", "AMS-PAID0001");
            assertThat(notification.isRead()).isFalse();
        });
        assertThat(inboxOf(otherRestaurant)).isEmpty();
    }

    @Test
    void anOrderThatWasAlreadyPaidDoesNotNotifyTwice() {
        var order = seed.order(UUID.randomUUID(), chezAwa, location, "AMS-PAID0002", "PENDING_PAYMENT");

        orderPayments.markPaid(order);
        inboxWhenAtLeast(chezAwa, 1);
        orderPayments.markPaid(order);

        assertThat(inboxWhenAtLeast(chezAwa, 2)).hasSize(1);
    }

    @Test
    void recordingASubscriptionPaymentTellsTheRestaurant() {
        seed.subscription(chezAwa, Instant.now().plus(Duration.ofDays(5)));
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.SUBSCRIPTION_MANAGE)));

        subscriptions.recordPayment(chezAwa, 2, "OM-123", null);

        assertThat(inboxWhenAtLeast(chezAwa, 1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.SUBSCRIPTION_PAYMENT_RECORDED);
            assertThat(notification.params()).containsEntry("months", "2");
        });
    }

    @Test
    void anUnpaidSubscriptionThatLapsesTellsTheRestaurantItIsSuspended() {
        seed.subscription(chezAwa, Instant.now().minus(Duration.ofDays(10)));

        var suspended = subscriptions.enforce();

        assertThat(suspended).isEqualTo(1);
        assertThat(inboxWhenAtLeast(chezAwa, 1)).singleElement()
            .satisfies(notification -> assertThat(notification.type()).isEqualTo(NotificationType.SUBSCRIPTION_LAPSED));
    }

    @Test
    void readingOneOrAllMarksOnlyTheRestaurantsOwn() {
        seed.order(UUID.randomUUID(), chezAwa, location, "AMS-PAID0003", "PENDING_PAYMENT");
        orderPayments.markPaid(seed.order(UUID.randomUUID(), chezAwa, location, "AMS-PAID0004", "PENDING_PAYMENT"));
        orderPayments.markPaid(seed.order(UUID.randomUUID(), otherRestaurant, seed.location(otherRestaurant, "Moussa", 12.6, -8.0, "OPEN", 10000), "AMS-PAID0005", "PENDING_PAYMENT"));
        var mine = inboxWhenAtLeast(chezAwa, 1).get(0);
        inboxWhenAtLeast(otherRestaurant, 1);
        assertThat(as(chezAwa, () -> notifications.unreadCount())).isEqualTo(1);

        assertThatThrownBy(() -> as(otherRestaurant, () -> {
            notifications.markRead(mine.id());
            return null;
        })).isInstanceOf(ResourceNotFoundException.class);
        as(chezAwa, () -> {
            notifications.markRead(mine.id());
            return null;
        });

        assertThat(as(chezAwa, () -> notifications.unreadCount())).isZero();
        assertThat(as(otherRestaurant, () -> notifications.unreadCount())).isEqualTo(1);
        as(otherRestaurant, () -> {
            notifications.markAllRead();
            return null;
        });
        assertThat(as(otherRestaurant, () -> notifications.unreadCount())).isZero();

        as(chezAwa, () -> {
            notifications.clear();
            return null;
        });
        assertThat(as(chezAwa, () -> notifications.pageOf(PageRequest.of(0, 20, 50)).total())).isZero();
        assertThat(as(otherRestaurant, () -> notifications.pageOf(PageRequest.of(0, 20, 50)).total())).isEqualTo(1);
    }
}
