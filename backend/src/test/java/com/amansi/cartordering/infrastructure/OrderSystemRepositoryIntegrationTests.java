package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class OrderSystemRepositoryIntegrationTests {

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

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    OrderSystemRepository system;

    StorefrontSeed seed;
    UUID business;
    UUID location;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
    }

    private UUID order(String reference, String status, Instant placedAt) {
        return seed.orderWithTotal(UUID.randomUUID(), business, location, reference, status, 6890, placedAt);
    }

    @Test
    void markPaidMovesAPendingOrderToPlacedOnce() {
        var id = order("AMS-AAAAAAAA", "PENDING_PAYMENT", NOON);

        assertThat(system.markPaid(id, NOON.plusSeconds(5))).isTrue();
        assertThat(seed.orderStatus(id)).isEqualTo("PLACED");
        assertThat(system.markPaid(id, NOON.plusSeconds(6))).isFalse();
    }

    @Test
    void markPaidNeverRevivesACancelledOrder() {
        var id = order("AMS-BBBBBBBB", "CANCELLED", NOON);

        assertThat(system.markPaid(id, NOON)).isFalse();
        assertThat(seed.orderStatus(id)).isEqualTo("CANCELLED");
    }

    @Test
    void statusOfReportsTheCurrentStatusOrNothing() {
        var id = order("AMS-CCCCCCCC", "PLACED", NOON);

        assertThat(system.statusOf(id)).contains(OrderStatus.PLACED);
        assertThat(system.statusOf(UUID.randomUUID())).isEmpty();
    }

    @Test
    void expiryCancelsOnlyOldPendingOrders() {
        var old = order("AMS-DDDDDDDD", "PENDING_PAYMENT", NOON.minusSeconds(3600));
        var fresh = order("AMS-EEEEEEEE", "PENDING_PAYMENT", NOON.minusSeconds(60));
        var paid = order("AMS-FFFFFFFF", "PLACED", NOON.minusSeconds(7200));
        var cancelled = order("AMS-GGGGGGGG", "CANCELLED", NOON.minusSeconds(7200));

        var expired = system.expireUnpaid(NOON.minusSeconds(900), NOON);

        assertThat(expired).isEqualTo(1);
        assertThat(seed.orderStatus(old)).isEqualTo("CANCELLED");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.orderStatus(paid)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(cancelled)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(old)).isEqualTo("PAYMENT_EXPIRED");
    }

    @Test
    void cancelledAmongReturnsOnlyCancelledIds() {
        var cancelled = order("AMS-HHHHHHHH", "CANCELLED", NOON);
        var placed = order("AMS-JJJJJJJJ", "PLACED", NOON);
        var pending = order("AMS-KKKKKKKK", "PENDING_PAYMENT", NOON);

        var result = system.cancelledAmong(Set.of(cancelled, placed, pending, UUID.randomUUID()));

        assertThat(result).containsExactly(cancelled);
        assertThat(system.cancelledAmong(Set.of())).isEmpty();
    }
}
