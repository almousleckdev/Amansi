package com.amansi.testsupport;

import org.junit.jupiter.api.BeforeAll;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;

public abstract class PostgresRedisIntegrationTest extends PostgresIntegrationTest {

    protected static final GenericContainer<?> redis = SharedContainers.redis();

    @DynamicPropertySource
    static void redisProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @BeforeAll
    static void flushSharedRedis() {
        SharedContainers.flushRedis();
    }
}
