package com.amansi.cartordering.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class OrderPaymentServicesIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    OrderPaymentQuery query;

    @Autowired
    OrderPaymentService service;

    @Autowired
    OrderService orders;

    StorefrontSeed seed;
    UUID business;
    UUID location;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    @Test
    void aPendingOrderOfTheCallerIsPayable() {
        var customer = UUID.randomUUID();
        var id = seed.orderWithTotal(customer, business, location, "AMS-AAAAAAAA", "PENDING_PAYMENT", 6890, NOON);

        var payable = asCustomer(customer, () -> query.findPayable(customer, id)).orElseThrow();

        assertThat(payable.orderId()).isEqualTo(id);
        assertThat(payable.customerId()).isEqualTo(customer);
        assertThat(payable.businessId()).isEqualTo(business);
        assertThat(payable.total()).isEqualTo(Money.of(6890, CurrencyCode.XOF));
        assertThat(payable.payable()).isTrue();
    }

    @Test
    void aPlacedOrderIsFoundButNotPayable() {
        var customer = UUID.randomUUID();
        var id = seed.orderWithTotal(customer, business, location, "AMS-BBBBBBBB", "PLACED", 6890, NOON);

        assertThat(asCustomer(customer, () -> query.findPayable(customer, id)).orElseThrow().payable()).isFalse();
    }

    @Test
    void aForeignOrMissingOrderIsEmpty() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var id = seed.orderWithTotal(owner, business, location, "AMS-CCCCCCCC", "PENDING_PAYMENT", 6890, NOON);

        assertThat(asCustomer(stranger, () -> query.findPayable(stranger, id))).isEmpty();
        assertThat(asCustomer(owner, () -> query.findPayable(owner, UUID.randomUUID()))).isEmpty();
    }

    @Test
    void markPaidPlacesAPendingOrderAndIsIdempotent() {
        var id = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-DDDDDDDD", "PENDING_PAYMENT", 6890, NOON);

        assertThat(service.markPaid(id)).isEqualTo(MarkPaidResult.PLACED);
        assertThat(service.markPaid(id)).isEqualTo(MarkPaidResult.ALREADY_PLACED);
        assertThat(seed.orderStatus(id)).isEqualTo("PLACED");
    }

    @Test
    void markPaidRefusesACancelledOrderAndAnUnknownOne() {
        var id = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-EEEEEEEE", "CANCELLED", 6890, NOON);

        assertThat(service.markPaid(id)).isEqualTo(MarkPaidResult.NOT_PAYABLE);
        assertThat(service.markPaid(UUID.randomUUID())).isEqualTo(MarkPaidResult.NOT_PAYABLE);
        assertThat(seed.orderStatus(id)).isEqualTo("CANCELLED");
    }

    @Test
    void cancelledAmongIsPublishedThroughTheQuery() {
        var cancelled = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-FFFFFFFF", "CANCELLED", 6890, NOON);
        var placed = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-GGGGGGGG", "PLACED", 6890, NOON);

        assertThat(query.cancelledAmong(Set.of(cancelled, placed))).containsExactly(cancelled);
    }

    @Test
    void aRacingCustomerCancelAndPaymentEndWithExactlyOneWinner() throws Exception {
        for (int round = 0; round < 10; round++) {
            var customer = UUID.randomUUID();
            var id = seed.orderWithTotal(customer, business, location, String.format("AMS-%08d", round),
                "PENDING_PAYMENT", 6890, NOON);
            var pool = Executors.newFixedThreadPool(2);
            var start = new CountDownLatch(1);
            Callable<String> pay = () -> {
                start.await();
                return service.markPaid(id).name();
            };
            Callable<String> cancel = () -> {
                start.await();
                try {
                    asCustomer(customer, () -> orders.cancel(customer, id));
                    return "CANCELLED_BY_CUSTOMER";
                } catch (ConflictException lost) {
                    return "CANCEL_LOST";
                }
            };
            var paid = pool.submit(pay);
            var cancelled = pool.submit(cancel);
            start.countDown();
            var payResult = paid.get(30, TimeUnit.SECONDS);
            var cancelResult = cancelled.get(30, TimeUnit.SECONDS);
            pool.shutdown();

            var finalStatus = seed.orderStatus(id);
            assertThat(finalStatus.equals("PLACED")).isEqualTo(cancelResult.equals("CANCEL_LOST"));
            if (payResult.equals("PLACED")) {
                assertThat(seed.orderPaidAt(id)).isNotNull();
                assertThat(finalStatus).isEqualTo(cancelResult.equals("CANCEL_LOST") ? "PLACED" : "CANCELLED");
            } else {
                assertThat(payResult).isEqualTo("NOT_PAYABLE");
                assertThat(cancelResult).isEqualTo("CANCELLED_BY_CUSTOMER");
                assertThat(finalStatus).isEqualTo("CANCELLED");
                assertThat(seed.orderPaidAt(id)).isNull();
            }
        }
    }
}
