package com.amansi.testsupport;

import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.utility.DockerImageName;

import java.io.IOException;

public final class SharedContainers {

    private static final PostgreSQLContainer<?> POSTGRES = startPostgres();
    private static final TestDatabase DATABASE = TestDatabase.migrate(POSTGRES);

    private SharedContainers() {
    }

    public static PostgreSQLContainer<?> postgres() {
        return POSTGRES;
    }

    public static GenericContainer<?> redis() {
        return RedisHolder.REDIS;
    }

    static TestDatabase database() {
        return DATABASE;
    }

    public static void flushRedis() {
        try {
            var result = redis().execInContainer("redis-cli", "flushall");
            if (result.getExitCode() != 0) {
                throw new IllegalStateException("redis flushall failed: " + result.getStderr());
            }
        } catch (IOException e) {
            throw new IllegalStateException("redis flushall failed", e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("redis flushall interrupted", e);
        }
    }

    private static PostgreSQLContainer<?> startPostgres() {
        var container = new PostgreSQLContainer<>(
                DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
            .withUsername("postgres")
            .withPassword("postgres")
            .withDatabaseName("amansi")
            .withInitScript("db-init/roles.sql")
            .withCommand("postgres", "-c", "fsync=off", "-c", "max_connections=500",
                "-c", "idle_in_transaction_session_timeout=60000");
        container.start();
        return container;
    }

    private static final class RedisHolder {

        private static final GenericContainer<?> REDIS = startRedis();

        private static GenericContainer<?> startRedis() {
            var container = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
                .withExposedPorts(6379);
            container.start();
            return container;
        }
    }
}
