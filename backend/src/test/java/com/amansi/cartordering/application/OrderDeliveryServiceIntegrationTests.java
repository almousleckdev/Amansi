package com.amansi.cartordering.application;

import com.amansi.testsupport.FixedNoonClockConfiguration;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

import java.time.Instant;
import java.util.UUID;

import static com.amansi.testsupport.FixedNoonClockConfiguration.NOON;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Import(FixedNoonClockConfiguration.class)
class OrderDeliveryServiceIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    OrderDeliveryService service;

    StorefrontSeed seed;
    UUID customer;
    UUID business;
    UUID location;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customer = UUID.randomUUID();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
    }

    private UUID orderIn(String reference, String status) {
        var id = seed.orderWithTotal(customer, business, location, reference, status, 6890, NOON);
        seed.orderLine(id, business, seed.product(business, seed.category("Mains " + reference, "ACTIVE"), "Riz", 2500, "ACTIVE"), 1, 2500);
        return id;
    }

    @Test
    void anOrderReadyForPickupBecomesDeliveredWithTheTime() {
        var id = orderIn("AMS-READY001", "READY_FOR_PICKUP");

        assertThat(service.markDelivered(id)).isTrue();

        assertThat(seed.orderStatus(id)).isEqualTo("DELIVERED");
        assertThat(seed.orderDeliveredAt(id)).isEqualTo(NOON);
    }

    @Test
    void markingTheSameOrderDeliveredTwiceChangesNothingTheSecondTime() {
        var id = orderIn("AMS-TWICE001", "READY_FOR_PICKUP");

        assertThat(service.markDelivered(id)).isTrue();
        assertThat(service.markDelivered(id)).isFalse();

        assertThat(seed.orderStatus(id)).isEqualTo("DELIVERED");
    }

    @Test
    void anOrderThatIsNotReadyForPickupIsNeverMarkedDelivered() {
        for (var status : new String[] {"PENDING_PAYMENT", "PLACED", "ACCEPTED", "PREPARING", "REJECTED", "CANCELLED"}) {
            var id = orderIn("AMS-" + status.substring(0, 4) + status.length(), status);

            assertThat(service.markDelivered(id)).as(status).isFalse();
            assertThat(seed.orderStatus(id)).isEqualTo(status);
        }
        assertThat(service.markDelivered(UUID.randomUUID())).isFalse();
    }
}
