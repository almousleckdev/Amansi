package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platform.api.ConflictException;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerDeliveryNotificationIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired MockMvc mockMvc;
    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired AccountNotificationService notifications;
    @Autowired TokenService tokenService;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);

    DispatchScenario scenario;
    UUID driverId;
    UUID customerId;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        driverId = scenario.approvedDriver();
        customerId = UUID.randomUUID();
    }

    private List<NotificationType> customerInbox() {
        return notifications.pageOf(customerId, new PageRequest(0, 50)).items().stream()
            .map(Notification::type)
            .toList();
    }

    private void awaitInbox(int size) {
        awaitCondition(() -> customerInbox().size() >= size);
    }

    private void awaitCondition(BooleanSupplier condition) {
        for (var attempt = 0; attempt < 100 && !condition.getAsBoolean(); attempt++) {
            try {
                Thread.sleep(100);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }

    @Test
    void theCustomerIsToldWhenARiderTakesTheOrderPicksItUpAndArrives() {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(customerId, Instant.now());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();

        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        awaitInbox(1);
        assertThat(customerInbox()).containsExactly(NotificationType.RIDER_ASSIGNED);

        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driverId, task.id(), step);
        }
        awaitInbox(4);

        assertThat(customerInbox()).containsExactlyInAnyOrder(
            NotificationType.RIDER_ASSIGNED, NotificationType.RIDER_AT_RESTAURANT, NotificationType.ORDER_PICKED_UP, NotificationType.RIDER_ARRIVED);
    }

    @Test
    void aRefusedRepeatOfAStepNeverNotifiesTwice() {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(customerId, Instant.now());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        for (var step : List.of(DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR)) {
            deliveries.advance(driverId, task.id(), step);
        }
        awaitInbox(3);

        assertThatThrownBy(() -> deliveries.advance(driverId, task.id(), DeliveryStatus.ARRIVED_AT_VENDOR))
            .isInstanceOf(ConflictException.class);
        pauseBriefly();

        assertThat(customerInbox()).containsExactlyInAnyOrder(
            NotificationType.RIDER_ASSIGNED, NotificationType.RIDER_AT_RESTAURANT, NotificationType.ORDER_PICKED_UP);
    }

    @Test
    void anAdminAssigningARiderByHandTellsTheCustomerToo() throws Exception {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(customerId, Instant.now());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        task.failDispatch(clock.instant());
        tasks.save(task);
        var adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        var manager = adminTokens.bearerWith(Set.of(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE));

        mockMvc.perform(post("/api/v1/admin/deliveries/" + task.id() + "/assign")
                .header("Authorization", manager).contentType(MediaType.APPLICATION_JSON)
                .content("{\"driverId\":\"" + driverId + "\"}"))
            .andExpect(status().isOk());

        awaitInbox(1);
        assertThat(customerInbox()).containsExactly(NotificationType.RIDER_ASSIGNED);
    }

    private static void pauseBriefly() {
        try {
            Thread.sleep(800);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }
}
