package com.amansi.cartordering.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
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

import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Supplier;
import java.util.random.RandomGenerator;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class OrderReferenceRetryIntegrationTests {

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

    static class ScriptedRandom implements RandomGenerator {

        private static final int[] SCRIPT = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1};
        private final AtomicInteger position = new AtomicInteger();

        @Override
        public long nextLong() {
            return 0;
        }

        @Override
        public int nextInt(int bound) {
            return SCRIPT[position.getAndIncrement() % SCRIPT.length];
        }
    }

    @TestConfiguration
    static class ScriptedReferences {

        @Bean
        @Primary
        RandomGenerator scriptedRandom() {
            return new ScriptedRandom();
        }
    }

    @Autowired
    OrderService orders;

    @Autowired
    CartService carts;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID product;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        product = seed.product(business, seed.category("Mains", "ACTIVE"), "Attieke", 1500, "ACTIVE");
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

    private String placeOrder(UUID customer) {
        var choice = new DeliveryChoice(null, 12.6968, -8.0029, "blue gate near Total", null, null);
        asCustomer(customer, () -> carts.addItem(customer, location, product, List.of(), 1));
        var total = asCustomer(customer, () -> orders.quote(customer, choice)).total();
        return asCustomer(customer, () -> orders.place(customer, choice, total)).reference();
    }

    @Test
    void aCollidingReferenceIsRegeneratedAndBothOrdersAreCreated() {
        var first = placeOrder(UUID.randomUUID());
        var second = placeOrder(UUID.randomUUID());

        assertThat(first).isEqualTo("AMS-AAAAAAAA");
        assertThat(second).isEqualTo("AMS-BBBBBBBB");
    }
}
