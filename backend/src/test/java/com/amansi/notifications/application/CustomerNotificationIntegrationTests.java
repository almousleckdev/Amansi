package com.amansi.notifications.application;

import com.amansi.booking.application.BookingStatusChanged;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.paymentscommission.application.PaymentRefunded;
import com.amansi.reviews.application.ReviewReplied;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class CustomerNotificationIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    AccountNotificationService notifications;

    @Autowired
    ApplicationEventPublisher events;

    @Autowired
    TransactionTemplate transaction;

    UUID customer;
    UUID otherCustomer;

    @BeforeEach
    void freshCustomers() {
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
        customer = UUID.randomUUID();
        otherCustomer = UUID.randomUUID();
    }

    private void publish(Object event) {
        transaction.executeWithoutResult(status -> events.publishEvent(event));
    }

    private List<Notification> inboxWhenAtLeast(UUID account, int count) {
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        var inbox = notifications.pageOf(account, PageRequest.of(0, 20, 50)).items();
        while (inbox.size() < count && Instant.now().isBefore(deadline)) {
            try {
                Thread.sleep(100);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                break;
            }
            inbox = notifications.pageOf(account, PageRequest.of(0, 20, 50)).items();
        }
        return inbox;
    }

    @Test
    void eachStepTheRestaurantTakesOnAnOrderTellsTheCustomer() {
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.ACCEPTED, null));
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.READY_FOR_PICKUP, null));
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-1", "Chez Awa", OrderStatus.DELIVERED, null));

        var types = inboxWhenAtLeast(customer, 4).stream().map(Notification::type).toList();

        assertThat(types).containsExactlyInAnyOrder(
            NotificationType.ORDER_ACCEPTED, NotificationType.ORDER_READY, NotificationType.ORDER_DELIVERED,
            NotificationType.REFERRAL_UNLOCKED);
    }

    @Test
    void aRefusedOrderCarriesTheReasonTheRestaurantGave() {
        var order = UUID.randomUUID();
        publish(new OrderStatusChanged(customer, order, "AMS-2", "Chez Awa", OrderStatus.REJECTED, "Out of rice"));

        assertThat(inboxWhenAtLeast(customer, 1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.ORDER_REJECTED);
            assertThat(notification.params()).containsEntry("reason", "Out of rice").containsEntry("businessName", "Chez Awa")
                .containsEntry("orderId", order.toString());
        });
    }

    @Test
    void statusesTheCustomerAlreadyKnowsAboutDoNotNotify() {
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-3", "Chez Awa", OrderStatus.PLACED, null));
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-3", "Chez Awa", OrderStatus.ACCEPTED, null));

        assertThat(inboxWhenAtLeast(customer, 2)).hasSize(1);
    }

    @Test
    void aBookingAnsweredOrCancelledByTheRestaurantTellsTheCustomer() {
        var startsAt = Instant.parse("2026-10-20T18:00:00Z");
        publish(new BookingStatusChanged(customer, "Chez Awa", "Hamdallaye", startsAt, BookingStatus.ACCEPTED, null));
        publish(new BookingStatusChanged(customer, "Chez Awa", "Hamdallaye", startsAt, BookingStatus.DECLINED, "Full"));
        publish(new BookingStatusChanged(customer, "Chez Awa", "Hamdallaye", startsAt, BookingStatus.PENDING, null));

        var inbox = inboxWhenAtLeast(customer, 3);

        assertThat(inbox).extracting(Notification::type)
            .containsExactlyInAnyOrder(NotificationType.BOOKING_ACCEPTED, NotificationType.BOOKING_DECLINED);
    }

    @Test
    void aRefundThatWasSentTellsTheCustomerHowMuch() {
        publish(new PaymentRefunded(customer, UUID.randomUUID(), Money.of(6890, CurrencyCode.XOF)));

        assertThat(inboxWhenAtLeast(customer, 1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.ORDER_REFUNDED);
            assertThat(notification.params()).containsEntry("amountMinorUnits", "6890").containsEntry("currency", "XOF");
        });
        assertThat(inboxWhenAtLeast(otherCustomer, 0)).isEmpty();
    }

    @Test
    void aReplyToAReviewTellsTheReviewer() {
        publish(new ReviewReplied(customer, UUID.randomUUID()));

        assertThat(inboxWhenAtLeast(customer, 1)).singleElement()
            .satisfies(notification -> assertThat(notification.type()).isEqualTo(NotificationType.REVIEW_REPLY));
    }

    @Test
    void aCustomerOnlySeesAndReadsTheirOwn() {
        publish(new OrderStatusChanged(customer, UUID.randomUUID(), "AMS-4", "Chez Awa", OrderStatus.ACCEPTED, null));
        var mine = inboxWhenAtLeast(customer, 1).get(0);

        assertThat(notifications.pageOf(otherCustomer, PageRequest.of(0, 20, 50)).items()).isEmpty();
        assertThatThrownBy(() -> notifications.markRead(otherCustomer, mine.id())).isInstanceOf(ResourceNotFoundException.class);
        assertThat(notifications.unreadCountOf(customer)).isEqualTo(1);
        notifications.markRead(customer, mine.id());
        assertThat(notifications.unreadCountOf(customer)).isZero();
    }
}
