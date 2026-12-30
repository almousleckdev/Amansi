package com.amansi.notifications.application;

import com.amansi.cartordering.application.VendorResponseTimeoutService;
import com.amansi.cartordering.application.OrderDeliveryService;
import com.amansi.cartordering.application.OrderReadyForPickup;
import com.amansi.deliverydispatch.application.DispatchFailed;
import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class RestaurantDeliveryNotificationIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired OrderDeliveryService orderDelivery;
    @Autowired VendorResponseTimeoutService timeout;
    @Autowired AccountNotificationService notifications;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);

    StorefrontSeed seed;
    DispatchScenario scenario;
    UUID driver;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        driver = scenario.approvedDriver();
    }

    private AccountInbox inboxOf(UUID business) {
        return new AccountInbox(notifications, business);
    }

    private UUID takenByTheRider(OrderReadyForPickup order) {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        dispatch.createTaskFor(order);
        dispatch.acceptOffer(driver, deliveries.currentOffer(driver).orElseThrow().offer().id());
        return tasks.findByOrderId(order.orderId()).orElseThrow().id();
    }

    @Test
    void theRestaurantFollowsItsOrderFromTheRiderToTheCustomer() {
        var order = scenario.readyOrder(UUID.randomUUID(), Instant.now());
        var task = takenByTheRider(order);
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driver, task, step);
        }
        orderDelivery.markDelivered(order.orderId());
        orderDelivery.markDelivered(order.orderId());

        var inbox = inboxOf(order.businessId());
        assertThat(inbox.whenAtLeast(4)).allSatisfy(notification -> assertThat(notification.params())
            .containsEntry("orderId", order.orderId().toString()).containsEntry("orderReference", order.reference()));
        assertThat(inbox.typesAfterAPause()).containsExactlyInAnyOrder(
            NotificationType.ORDER_RIDER_ASSIGNED, NotificationType.ORDER_RIDER_AT_RESTAURANT,
            NotificationType.ORDER_HANDED_TO_RIDER, NotificationType.ORDER_REACHED_CUSTOMER);
    }

    @Test
    void theRestaurantIsToldWhenTheRiderGivesTheOrderUp() {
        var customer = UUID.randomUUID();
        var order = scenario.readyOrder(customer, Instant.now());
        var task = takenByTheRider(order);

        deliveries.release(driver, task, "Panne de moto");

        inboxOf(order.businessId()).whenAtLeast(2);
        assertThat(inboxOf(order.businessId()).types()).contains(NotificationType.ORDER_RIDER_LEFT);
        assertThat(inboxOf(order.businessId()).all()).noneSatisfy(notification ->
            assertThat(notification.params()).containsValue("Panne de moto"));
        inboxOf(customer).whenAtLeast(2);
        assertThat(inboxOf(customer).all()).anySatisfy(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.RIDER_CHANGED);
            assertThat(notification.params()).containsEntry("orderId", order.orderId().toString());
        });
    }

    @Test
    void onlyTheRestaurantOfTheOrderIsToldThatNoRiderWasFound() {
        var mine = seed.business("Chez Awa", "ACTIVE");
        var other = seed.business("Chez Moussa", "ACTIVE");

        transaction.executeWithoutResult(status -> events.publishEvent(
            new DispatchFailed(UUID.randomUUID(), UUID.randomUUID(), "AMS-1", mine, "Chez Awa")));

        assertThat(inboxOf(mine).whenAtLeast(1)).singleElement()
            .satisfies(notification -> assertThat(notification.type()).isEqualTo(NotificationType.ORDER_RIDER_NOT_FOUND));
        assertThat(inboxOf(other).all()).isEmpty();
    }

    @Test
    void anOrderCancelledForLackOfAnAnswerIsAnnouncedOnce() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        var customer = UUID.randomUUID();
        var paidAt = clock.instant().minus(Duration.ofHours(1));
        var order = seed.orderWithTotal(customer, business, location, "AMS-LATE0001", "PLACED", 6890, paidAt);
        seed.markOrderPaid(order, paidAt);
        seed.setOrderStatus(order, "PLACED");

        timeout.cancelUnanswered();
        timeout.cancelUnanswered();

        assertThat(inboxOf(business).whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.ORDER_UNANSWERED);
            assertThat(notification.params()).containsEntry("orderId", order.toString());
        });
        assertThat(inboxOf(business).typesAfterAPause()).hasSize(1);
        assertThat(inboxOf(customer).whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.ORDER_CANCELLED_NO_ANSWER);
            assertThat(notification.params()).containsEntry("businessName", "Chez Awa");
        });
    }
}
