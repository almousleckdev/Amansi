package com.amansi.cartordering.application;

import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class OrderExpiryIntegrationTests extends PostgresIntegrationTest {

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
    OrderExpiryService expiry;

    @Autowired
    OrderExpiryJob job;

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

    @Test
    void theExpiryServiceCancelsOnlyOrdersOlderThanTheWindow() {
        var old = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-AAAAAAAA", "PENDING_PAYMENT", 6890,
            NOON.minus(Duration.ofMinutes(16)));
        var fresh = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-BBBBBBBB", "PENDING_PAYMENT", 6890,
            NOON.minus(Duration.ofMinutes(14)));
        var paid = seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-CCCCCCCC", "PLACED", 6890,
            NOON.minus(Duration.ofHours(3)));

        var expired = expiry.expireUnpaid();

        assertThat(expired).isEqualTo(1);
        assertThat(seed.orderStatus(old)).isEqualTo("CANCELLED");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.orderStatus(paid)).isEqualTo("PLACED");
    }

    @Test
    void theJobRunsTheServiceOnceOnDemand() {
        seed.orderWithTotal(UUID.randomUUID(), business, location, "AMS-DDDDDDDD", "PENDING_PAYMENT", 6890,
            NOON.minus(Duration.ofMinutes(30)));

        job.runOnce();

        assertThat(seed.orderStatus(seed.orderIdByReference("AMS-DDDDDDDD"))).isEqualTo("CANCELLED");
    }
}
