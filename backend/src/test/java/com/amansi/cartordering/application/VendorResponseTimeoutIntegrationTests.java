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
class VendorResponseTimeoutIntegrationTests extends PostgresIntegrationTest {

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
    VendorResponseTimeoutService service;

    @Autowired
    VendorResponseTimeoutJob job;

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

    private UUID paid(String reference, String status, Instant paidAt) {
        var id = seed.orderWithTotal(UUID.randomUUID(), business, location, reference, status, 6890,
            paidAt.minusSeconds(60));
        seed.markOrderPaid(id, paidAt);
        seed.setOrderStatus(id, status);
        return id;
    }

    @Test
    void theServiceCancelsOnlyOrdersPaidMoreThanTheWindowAgo() {
        var stale = paid("AMS-AAAAAAAA", "PLACED", NOON.minus(Duration.ofMinutes(16)));
        var fresh = paid("AMS-BBBBBBBB", "PLACED", NOON.minus(Duration.ofMinutes(14)));
        var accepted = paid("AMS-CCCCCCCC", "ACCEPTED", NOON.minus(Duration.ofMinutes(60)));

        var cancelled = service.cancelUnanswered();

        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(accepted)).isEqualTo("ACCEPTED");
    }

    @Test
    void theJobRunsTheServiceOnDemand() {
        var stale = paid("AMS-DDDDDDDD", "PLACED", NOON.minus(Duration.ofMinutes(30)));

        job.runOnce();

        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
    }
}
