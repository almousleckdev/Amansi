package com.amansi.testsupport;

import org.junit.jupiter.api.BeforeAll;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;

public abstract class PostgresIntegrationTest {

    protected static final PostgreSQLContainer<?> postgres = SharedContainers.postgres();

    @DynamicPropertySource
    static void postgresProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", () -> SharedContainers.redis().getHost());
        registry.add("spring.data.redis.port", () -> SharedContainers.redis().getMappedPort(6379));
        registry.add("amansi.storefront.enforce-delivery-area", () -> "true");
        registry.add("amansi.dev-seed.reviews", () -> "false");
        registry.add("amansi.dev-seed.restaurants", () -> "false");
    }

    @BeforeAll
    static void resetSharedDatabase() {
        TestDatabase.reset();
    }
}
