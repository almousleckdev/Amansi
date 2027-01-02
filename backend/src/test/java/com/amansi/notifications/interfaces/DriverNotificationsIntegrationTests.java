package com.amansi.notifications.interfaces;

import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.application.AdminWithdrawalService;
import com.amansi.paymentscommission.application.DriverEarningsService;
import com.amansi.paymentscommission.application.DriverPayoutAccountService;
import com.amansi.paymentscommission.domain.EarningsPeriod;
import com.amansi.paymentscommission.application.DriverWithdrawalService;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DriverNotificationsIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BASE = "/api/v1/driver/notifications";

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverPayoutAccountService payoutAccounts;
    @Autowired DriverWithdrawalService withdrawals;
    @Autowired AdminWithdrawalService adminWithdrawals;
    @Autowired DriverEarningsService earningsService;

    DispatchScenario scenario;
    UUID driverId;
    String driver;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        driverId = scenario.approvedDriver();
        driver = bearer(driverId, ActorType.DRIVER);
    }

    @AfterEach
    void clearAdmin() {
        AdminActorContext.clear();
    }

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(id, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private JsonNode list(String token) throws Exception {
        return objectMapper.readTree(
            mockMvc.perform(get(BASE).header("Authorization", token)).andExpect(status().isOk()).andReturn()
                .getResponse().getContentAsString());
    }

    private long unread(String token) throws Exception {
        return objectMapper.readTree(
            mockMvc.perform(get(BASE + "/unread-count").header("Authorization", token)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString()).get("unread").asLong();
    }

    private void awaitCondition(BooleanSupplier condition) throws InterruptedException {
        for (var attempt = 0; attempt < 100 && !condition.getAsBoolean(); attempt++) {
            Thread.sleep(100);
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }

    private long countOf(String type) throws Exception {
        var found = 0;
        for (var item : list(driver).get("items")) {
            if (item.get("type").asString().equals(type)) {
                found++;
            }
        }
        return found;
    }

    private void deliverOne() throws Exception {
        var event = scenario.readyOrder(UUID.randomUUID(), Instant.now());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driverId, task.id(), step);
        }
        deliveries.complete(driverId, task.id(), task.deliveryCode());
    }

    @Test
    void everyRouteNeedsADriverToken() throws Exception {
        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/unread-count").header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/read-all")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/" + UUID.randomUUID() + "/read")).andExpect(status().isUnauthorized());
    }

    @Test
    void aDriverStartsWithNoNotifications() throws Exception {
        assertThat(list(driver).get("total").asInt()).isZero();
        assertThat(unread(driver)).isZero();
    }

    @Test
    void anOfferACompletedDeliveryAndAPaidWithdrawalEachNotifyTheDriver() throws Exception {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));

        deliverOne();
        awaitCondition(() -> {
            try {
                return countOf("NEW_DELIVERY_OFFER") == 1 && countOf("EARNING_ADDED") == 1;
            } catch (Exception e) {
                return false;
            }
        });

        var items = list(driver).get("items");
        JsonNode offer = null;
        JsonNode earning = null;
        for (var item : items) {
            if (item.get("type").asString().equals("NEW_DELIVERY_OFFER")) offer = item;
            if (item.get("type").asString().equals("EARNING_ADDED")) earning = item;
        }
        assertThat(offer.get("params").get("pickupName").asString()).isEqualTo("Le Jardin");
        assertThat(earning.get("params").get("amountMinorUnits").asString()).isEqualTo("1850");
        assertThat(earning.get("params").get("orderReference").asString()).startsWith("AMS-");
        assertThat(earning.get("read").asBoolean()).isFalse();

        awaitEarningRecorded();
        payoutAccounts.save(driverId, "moussa@email.com");
        var withdrawal = withdrawals.request(driverId, 1500, null);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.PAYOUT_MANAGE)));
        adminWithdrawals.markPaid(withdrawal.id());
        awaitCondition(() -> {
            try {
                return countOf("WITHDRAWAL_PAID") == 1;
            } catch (Exception e) {
                return false;
            }
        });
    }

    private void awaitEarningRecorded() throws InterruptedException {
        awaitCondition(() -> earningsService.summary(driverId, EarningsPeriod.TODAY).available().amountMinorUnits() >= 1850);
    }

    @Test
    void aRejectedWithdrawalNotifiesWithTheReason() throws Exception {
        payoutAccounts.save(driverId, "moussa@email.com");
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        deliverOne();
        awaitCondition(() -> {
            try {
                return countOf("EARNING_ADDED") == 1;
            } catch (Exception e) {
                return false;
            }
        });
        awaitEarningRecorded();
        var withdrawal = withdrawals.request(driverId, 1000, null);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.PAYOUT_MANAGE)));

        adminWithdrawals.reject(withdrawal.id(), "Compte invalide");

        awaitCondition(() -> {
            try {
                return countOf("WITHDRAWAL_REJECTED") == 1;
            } catch (Exception e) {
                return false;
            }
        });
        for (var item : list(driver).get("items")) {
            if (item.get("type").asString().equals("WITHDRAWAL_REJECTED")) {
                assertThat(item.get("params").get("reason").asString()).isEqualTo("Compte invalide");
            }
        }
    }

    @Test
    void readingOneOrAllClearsTheUnreadCountAndOtherDriversAreUntouched() throws Exception {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var other = scenario.approvedDriver();
        var otherToken = bearer(other, ActorType.DRIVER);
        deliverOne();
        awaitCondition(() -> {
            try {
                return unread(driver) >= 2;
            } catch (Exception e) {
                return false;
            }
        });
        var firstId = list(driver).get("items").get(0).get("id").asString();

        mockMvc.perform(post(BASE + "/" + firstId + "/read").header("Authorization", driver))
            .andExpect(status().isNoContent());
        assertThat(unread(driver)).isEqualTo(1);
        mockMvc.perform(post(BASE + "/" + firstId + "/read").header("Authorization", otherToken))
            .andExpect(status().isNotFound());
        mockMvc.perform(post(BASE + "/read-all").header("Authorization", driver)).andExpect(status().isNoContent());

        mockMvc.perform(delete(BASE).header("Authorization", otherToken)).andExpect(status().isNoContent());
        assertThat(list(driver).get("total").asInt()).isPositive();
        mockMvc.perform(delete(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE).header("Authorization", driver)).andExpect(status().isNoContent());
        assertThat(list(driver).get("total").asInt()).isZero();

        assertThat(unread(driver)).isZero();
        assertThat(unread(otherToken)).isZero();
        assertThat(list(otherToken).get("total").asInt()).isZero();
    }
}
